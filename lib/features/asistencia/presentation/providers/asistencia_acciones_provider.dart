import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/infrastructure/errors/auth_errors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/domain.dart';
import 'asistencia_providers.dart';

/// Acciones sobre la asistencia de un empleado. El estado es el conjunto de
/// empleados con una petición en curso (para mostrar el indicador de carga
/// en su tarjeta y evitar envíos dobles).
final asistenciaAccionesProvider =
    NotifierProvider.autoDispose<AsistenciaAccionesNotifier, Set<int>>(
      AsistenciaAccionesNotifier.new,
    );

class AsistenciaAccionesNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  AsistenciaRepository get _repo => ref.read(asistenciaRepositoryProvider);
  DateTime get _fecha => ref.read(asistenciaFiltrosProvider).fecha;

  /// Validaciones de la web antes de modificar. Regresa el mensaje de error
  /// o null si se puede continuar.
  String? validarEdicion() {
    final nomina = ref.read(nominaSeleccionadaProvider);
    if (nomina == null) return 'Selecciona una nómina.';

    if (!nomina.permiteFecha(_fecha)) {
      return 'La fecha asistencia no se encuentra dentro del rango de la nómina seleccionada.';
    }

    final empleados = ref.read(asistenciasProvider).value ?? const [];
    if (empleados.any((e) => e.autorizado)) {
      return 'La fecha seleccionada se encuentra autorizada y no es posible modificar.';
    }
    return null;
  }

  /// Doble toque en "Asistencia": A → F → I → V → D → A.
  Future<String?> cambiarAsistencia(AsistenciaEmpleado empleado) => _ejecutar(
    empleado,
    (nomina) => _repo.registrarAsistencia(
      empleado: empleado,
      nomina: nomina,
      fecha: _fecha,
      valorDia: siguienteValorDia(empleado.valorDia),
    ),
  );

  Future<String?> guardarFoto(
    AsistenciaEmpleado empleado, {
    required String fotoBase64,
    required String comentario,
  }) => _ejecutar(
    empleado,
    (nomina) => _repo.guardarFoto(
      empleado: empleado,
      nomina: nomina,
      fecha: _fecha,
      fotoBase64: fotoBase64,
      comentario: comentario,
    ),
  );

  Future<String?> editarHora(AsistenciaEmpleado empleado, TimeOfDay hora) {
    if (empleado.asistenciaId == 0) {
      return Future.value('Primero registra la asistencia del empleado.');
    }
    final fecha = _fecha;
    return _ejecutar(
      empleado,
      (nomina) => _repo.editarHora(
        empleado: empleado,
        nomina: nomina,
        fecha: fecha,
        hora: DateTime(
          fecha.year,
          fecha.month,
          fecha.day,
          hora.hour,
          hora.minute,
        ),
      ),
    );
  }

  /// Doble toque en "Fecha salida".
  Future<String?> registrarSalida(AsistenciaEmpleado empleado) {
    if (empleado.asistenciaId == 0) {
      return Future.value('Primero registra la asistencia del empleado.');
    }
    return _ejecutar(
      empleado,
      (nomina) => _repo.registrarSalida(
        empleado: empleado,
        nomina: nomina,
        fecha: _fecha,
      ),
    );
  }

  /// "Mover de centro de costo": cambia la sucursal del contrato.
  Future<String?> cambiarCentroCosto(
    AsistenciaEmpleado empleado,
    int sucursalId,
  ) {
    final idUsuario = ref.read(authProvider).user?.id;
    if (idUsuario == null) return Future.value('Inicia sesión de nuevo.');
    if (!empleado.puedeMoverCentroCosto) {
      return Future.value('El empleado no tiene un contrato vigente.');
    }
    return _ejecutar(
      empleado,
      validar: false,
      (_) => _repo.cambiarCentroCosto(
        idUsuario: idUsuario,
        empleado: empleado,
        sucursalId: sucursalId,
      ),
    );
  }

  /// Valida, marca al empleado como "en proceso", ejecuta la petición y
  /// recarga la lista. Regresa el mensaje de error o null si todo salió bien.
  Future<String?> _ejecutar(
    AsistenciaEmpleado empleado,
    Future<void> Function(Nomina nomina) request, {
    bool validar = true,
  }) async {
    if (state.contains(empleado.empleadoId)) return null;

    final error = validar ? validarEdicion() : null;
    if (error != null) return error;
    final nomina = ref.read(nominaSeleccionadaProvider);
    if (nomina == null) return 'Selecciona una nómina.';

    state = {...state, empleado.empleadoId};
    try {
      await request(nomina);
      ref.invalidate(asistenciasProvider);
      return null;
    } on SessionExpired {
      await ref
          .read(authProvider.notifier)
          .logout('Tu sesión expiró. Inicia sesión de nuevo.');
      return null;
    } on CustomError catch (e) {
      return e.message;
    } catch (_) {
      return 'Ocurrió un error inesperado';
    } finally {
      if (ref.mounted) {
        state = {...state}..remove(empleado.empleadoId);
      }
    }
  }
}
