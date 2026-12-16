import '../../domain/domain.dart';

class AsistenciaRepositoryImpl extends AsistenciaRepository {
  final AsistenciaDataSource dataSource;

  AsistenciaRepositoryImpl(this.dataSource);

  @override
  Future<List<Nomina>> getNominasAbiertas(int idEmpresa) =>
      dataSource.getNominasAbiertas(idEmpresa);

  @override
  Future<List<AsistenciaEmpleado>> getAsistencias({
    required int idEmpresa,
    required Nomina nomina,
    required DateTime fechaRegistro,
  }) => dataSource.getAsistencias(
    idEmpresa: idEmpresa,
    nomina: nomina,
    fechaRegistro: fechaRegistro,
  );

  @override
  Future<void> registrarAsistencia({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required String valorDia,
  }) => dataSource.registrarAsistencia(
    empleado: empleado,
    nomina: nomina,
    fecha: fecha,
    valorDia: valorDia,
  );

  @override
  Future<void> guardarFoto({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required String fotoBase64,
    required String comentario,
  }) => dataSource.guardarFoto(
    empleado: empleado,
    nomina: nomina,
    fecha: fecha,
    fotoBase64: fotoBase64,
    comentario: comentario,
  );

  @override
  Future<void> editarHora({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required DateTime hora,
  }) => dataSource.editarHora(
    empleado: empleado,
    nomina: nomina,
    fecha: fecha,
    hora: hora,
  );

  @override
  Future<void> registrarSalida({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
  }) => dataSource.registrarSalida(
    empleado: empleado,
    nomina: nomina,
    fecha: fecha,
  );

  @override
  Future<List<Sucursal>> getSucursales(int idEmpresa) =>
      dataSource.getSucursales(idEmpresa);

  @override
  Future<void> cambiarCentroCosto({
    required int idUsuario,
    required AsistenciaEmpleado empleado,
    required int sucursalId,
  }) => dataSource.cambiarCentroCosto(
    idUsuario: idUsuario,
    empleado: empleado,
    sucursalId: sucursalId,
  );

  @override
  Future<void> autorizar(List<int> asistenciaIds) =>
      dataSource.autorizar(asistenciaIds);

  @override
  Future<void> aplicarDescanso({
    required List<AsistenciaEmpleado> empleados,
    required Nomina nomina,
    required DateTime fecha,
  }) => dataSource.aplicarDescanso(
    empleados: empleados,
    nomina: nomina,
    fecha: fecha,
  );

  @override
  Future<void> sincronizar(DateTime fecha) => dataSource.sincronizar(fecha);

  @override
  Future<int> enviarIncidencias({
    required int idUsuario,
    required int corporativoId,
    required int idEmpresa,
    required Nomina nomina,
  }) => dataSource.enviarIncidencias(
    idUsuario: idUsuario,
    corporativoId: corporativoId,
    idEmpresa: idEmpresa,
    nomina: nomina,
  );

  @override
  Future<PermisosAsistencia> getPermisos({
    required int idUsuario,
    required int idEmpresa,
  }) => dataSource.getPermisos(idUsuario: idUsuario, idEmpresa: idEmpresa);
}
