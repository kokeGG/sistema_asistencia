import '../domain.dart';

abstract class AsistenciaDataSource {
  Future<List<Nomina>> getNominasAbiertas(int idEmpresa);

  Future<List<AsistenciaEmpleado>> getAsistencias({
    required int idEmpresa,
    required Nomina nomina,
    required DateTime fechaRegistro,
  });

  /// Registra o cambia el valor del día (A, F, I, V, D).
  Future<void> registrarAsistencia({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required String valorDia,
  });

  /// Guarda la foto de asistencia del día con un comentario opcional.
  Future<void> guardarFoto({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required String fotoBase64,
    required String comentario,
  });

  /// Cambia la hora de entrada del registro de asistencia.
  Future<void> editarHora({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
    required DateTime hora,
  });

  /// Registra la hora de salida (doble toque en "Fecha salida").
  Future<void> registrarSalida({
    required AsistenciaEmpleado empleado,
    required Nomina nomina,
    required DateTime fecha,
  });

  /// Centros de costo de la empresa.
  Future<List<Sucursal>> getSucursales(int idEmpresa);

  /// Cambia el centro de costo del contrato del empleado.
  Future<void> cambiarCentroCosto({
    required int idUsuario,
    required AsistenciaEmpleado empleado,
    required int sucursalId,
  });

  /// Autoriza los registros de asistencia indicados.
  Future<void> autorizar(List<int> asistenciaIds);

  /// Registra "D" (descanso) a los empleados indicados.
  Future<void> aplicarDescanso({
    required List<AsistenciaEmpleado> empleados,
    required Nomina nomina,
    required DateTime fecha,
  });

  /// Trae las asistencias del biométrico para la fecha.
  Future<void> sincronizar(DateTime fecha);

  /// Envía a la nómina las incidencias autorizadas del periodo. Regresa
  /// cuántos registros se enviaron.
  Future<int> enviarIncidencias({
    required int idUsuario,
    required int corporativoId,
    required int idEmpresa,
    required Nomina nomina,
  });

  /// Permisos del usuario en asistencia para la empresa indicada.
  Future<PermisosAsistencia> getPermisos({
    required int idUsuario,
    required int idEmpresa,
  });
}
