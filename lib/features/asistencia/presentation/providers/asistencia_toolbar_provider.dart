import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/infrastructure/errors/auth_errors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/domain.dart';
import 'asistencia_acciones_provider.dart';
import 'asistencia_providers.dart';

/// Resultado de una acción de la barra superior.
class ResultadoAccion {
  final bool ok;
  final String mensaje;
  const ResultadoAccion.ok(this.mensaje) : ok = true;
  const ResultadoAccion.error(this.mensaje) : ok = false;
}

/// Sucursales (centros de costo) de la empresa seleccionada.
final sucursalesProvider = FutureProvider.autoDispose<List<Sucursal>>((ref) {
  final idEmpresa = ref.watch(authProvider.select((s) => s.empresa?.id));
  if (idEmpresa == null) return Future.value(const []);
  return ref.watch(asistenciaRepositoryProvider).getSucursales(idEmpresa);
});

/// Acciones de la barra superior (autorizar, aplicar a nómina, aplicar
/// descanso, sincronizar). El estado indica si hay una acción en curso.
final asistenciaToolbarProvider =
    NotifierProvider.autoDispose<AsistenciaToolbarNotifier, bool>(
      AsistenciaToolbarNotifier.new,
    );

class AsistenciaToolbarNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  AsistenciaRepository get _repo => ref.read(asistenciaRepositoryProvider);
  DateTime get _fecha => ref.read(asistenciaFiltrosProvider).fecha;

  /// Filas de la tabla: los filtros de la pantalla, sin la búsqueda.
  List<AsistenciaEmpleado> get filas {
    final filtros = ref.read(asistenciaFiltrosProvider).copyWith(busqueda: '');
    final empleados = ref.read(asistenciasProvider).value ?? const [];
    return aplicarFiltros(empleados, filtros);
  }

  /// Validación previa a confirmar. Regresa el mensaje de error o null.
  String? validarAutorizar() {
    if (ref.read(nominaSeleccionadaProvider) == null) {
      return 'Selecciona una nómina.';
    }
    if (idsPorAutorizar(filas).isEmpty) {
      return 'Los registros que intenta enviar ya fueron enviados o aun no tiene registro de incidencias';
    }
    return null;
  }

  String? validarDescanso() {
    final error = ref
        .read(asistenciaAccionesProvider.notifier)
        .validarEdicion();
    if (error != null) return error;
    if (sinValorDia(filas).isEmpty) {
      return 'Todos los empleados ya tienen registro en la fecha seleccionada.';
    }
    return null;
  }

  String? validarNomina() {
    if (ref.read(nominaSeleccionadaProvider) == null) {
      return 'Selecciona una nómina.';
    }
    final auth = ref.read(authProvider);
    if (auth.user == null) return 'Inicia sesión de nuevo.';
    if (auth.empresa?.corporativoId == null) {
      return 'Vuelve a elegir la empresa para continuar.';
    }
    return null;
  }

  Future<ResultadoAccion> autorizar() => _ejecutar(validarAutorizar, () async {
    final ids = idsPorAutorizar(filas);
    await _repo.autorizar(ids);
    return 'Se autorizaron ${ids.length} registros.';
  });

  Future<ResultadoAccion> aplicarDescanso() =>
      _ejecutar(validarDescanso, () async {
        final empleados = sinValorDia(filas);
        await _repo.aplicarDescanso(
          empleados: empleados,
          nomina: ref.read(nominaSeleccionadaProvider)!,
          fecha: _fecha,
        );
        return 'Se aplicó descanso a ${empleados.length} empleados.';
      });

  Future<ResultadoAccion> sincronizar() => _ejecutar(() => null, () async {
    await _repo.sincronizar(_fecha);
    return 'Asistencia sincronizada.';
  });

  Future<ResultadoAccion> enviarIncidencias() =>
      _ejecutar(validarNomina, () async {
        final auth = ref.read(authProvider);
        final total = await _repo.enviarIncidencias(
          idUsuario: auth.user!.id,
          corporativoId: auth.empresa!.corporativoId!,
          idEmpresa: auth.empresa!.id,
          nomina: ref.read(nominaSeleccionadaProvider)!,
        );
        return 'Se enviaron $total incidencias a la nómina.';
      });

  Future<ResultadoAccion> _ejecutar(
    String? Function() validar,
    Future<String> Function() request,
  ) async {
    if (state) {
      return const ResultadoAccion.error(
        'Espera a que termine la acción en curso.',
      );
    }
    final error = validar();
    if (error != null) return ResultadoAccion.error(error);

    state = true;
    try {
      final mensaje = await request();
      ref.invalidate(asistenciasProvider);
      return ResultadoAccion.ok(mensaje);
    } on SessionExpired {
      await ref
          .read(authProvider.notifier)
          .logout('Tu sesión expiró. Inicia sesión de nuevo.');
      return const ResultadoAccion.error('Tu sesión expiró.');
    } on CustomError catch (e) {
      return ResultadoAccion.error(e.message);
    } catch (_) {
      return const ResultadoAccion.error('Ocurrió un error inesperado');
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
