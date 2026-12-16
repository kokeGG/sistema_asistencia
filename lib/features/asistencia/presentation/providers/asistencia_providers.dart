import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../shared/presentation/helpers/session_guard.dart';
import '../../domain/domain.dart';
import '../../infrastructure/datasources/asistencia_datasource_impl.dart';
import '../../infrastructure/repositories/asistencia_repository_impl.dart';
import 'asistencia_filtros.dart';

export 'asistencia_filtros.dart';

final asistenciaRepositoryProvider = Provider<AsistenciaRepository>((ref) {
  final accessToken =
      ref.watch(authProvider.select((s) => s.user?.token)) ?? '';
  return AsistenciaRepositoryImpl(
    AsistenciaDataSourceImpl(accessToken: accessToken),
  );
});

final _empresaIdProvider = Provider<int?>(
  (ref) => ref.watch(authProvider.select((s) => s.empresa?.id)),
);

/// Nóminas abiertas de la empresa seleccionada.
final nominasAbiertasProvider = FutureProvider.autoDispose<List<Nomina>>((ref) {
  final idEmpresa = ref.watch(_empresaIdProvider);
  if (idEmpresa == null) return Future.value(const []);

  return withSessionGuard(
    ref,
    () => ref.watch(asistenciaRepositoryProvider).getNominasAbiertas(idEmpresa),
    onExpired: const [],
  );
});

final asistenciaFiltrosProvider =
    NotifierProvider.autoDispose<AsistenciaFiltrosNotifier, AsistenciaFiltros>(
      AsistenciaFiltrosNotifier.new,
    );

class AsistenciaFiltrosNotifier extends Notifier<AsistenciaFiltros> {
  @override
  AsistenciaFiltros build() {
    final hoy = DateTime.now();
    return AsistenciaFiltros(fecha: DateTime(hoy.year, hoy.month, hoy.day));
  }

  void setNomina(Nomina nomina) => state = state.copyWith(nomina: nomina);
  void setFecha(DateTime fecha) => state = state.copyWith(fecha: fecha);
  void setSoloEmpleadosNomina(bool value) =>
      state = state.copyWith(soloEmpleadosNomina: value);
  void setEstatus(EstatusEmpleadoFiltro estatus) =>
      state = state.copyWith(estatus: estatus);
  void setBusqueda(String value) => state = state.copyWith(busqueda: value);
}

/// Nómina en uso: la que eligió el usuario o, por defecto, la primera
/// abierta (la más reciente).
final nominaSeleccionadaProvider = Provider.autoDispose<Nomina?>((ref) {
  final elegida = ref.watch(asistenciaFiltrosProvider.select((f) => f.nomina));
  if (elegida != null) return elegida;
  final nominas = ref.watch(nominasAbiertasProvider).value;
  return (nominas == null || nominas.isEmpty) ? null : nominas.first;
});

/// Asistencia de todos los empleados para la nómina y fecha elegidas.
final asistenciasProvider =
    FutureProvider.autoDispose<List<AsistenciaEmpleado>>((ref) {
      final idEmpresa = ref.watch(_empresaIdProvider);
      final nomina = ref.watch(nominaSeleccionadaProvider);
      final fecha = ref.watch(asistenciaFiltrosProvider.select((f) => f.fecha));
      if (idEmpresa == null || nomina == null) return Future.value(const []);

      return withSessionGuard(
        ref,
        () => ref
            .watch(asistenciaRepositoryProvider)
            .getAsistencias(
              idEmpresa: idEmpresa,
              nomina: nomina,
              fechaRegistro: fecha,
            ),
        onExpired: const [],
      );
    });

/// Asistencia con los filtros locales aplicados (check, estatus, búsqueda).
final asistenciasFiltradasProvider =
    Provider.autoDispose<AsyncValue<List<AsistenciaEmpleado>>>((ref) {
      final filtros = ref.watch(asistenciaFiltrosProvider);
      return ref
          .watch(asistenciasProvider)
          .whenData((empleados) => aplicarFiltros(empleados, filtros));
    });

/// Permisos del usuario en asistencia para la empresa seleccionada. Mientras
/// cargan, o si fallan, no se permite ninguna acción.
final permisosAsistenciaProvider =
    FutureProvider.autoDispose<PermisosAsistencia>((ref) {
      final idUsuario = ref.watch(authProvider.select((s) => s.user?.id));
      final idEmpresa = ref.watch(_empresaIdProvider);
      if (idUsuario == null || idEmpresa == null) {
        return Future.value(PermisosAsistencia.ninguno);
      }
      return withSessionGuard(
        ref,
        () => ref
            .watch(asistenciaRepositoryProvider)
            .getPermisos(idUsuario: idUsuario, idEmpresa: idEmpresa),
        onExpired: PermisosAsistencia.ninguno,
      );
    });

/// Permisos ya resueltos (ninguno mientras cargan o si hubo error).
final permisosProvider = Provider.autoDispose<PermisosAsistencia>(
  (ref) =>
      ref.watch(permisosAsistenciaProvider).value ?? PermisosAsistencia.ninguno,
);
