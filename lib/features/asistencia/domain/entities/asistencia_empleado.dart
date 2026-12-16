import 'dart:typed_data';

/// Registro de asistencia de un empleado para un día
/// (GET AsistenciaEmpleado/Empresa/{empresa}).
class AsistenciaEmpleado {
  final int empleadoId;
  final int empresaId;
  final int sucursalId;
  final String nombreCompleto;
  final String centroCosto;
  final String departamento;
  final String puesto;
  final int contratoId;
  final int nominaId;
  final int incidenciaId;
  final int asistenciaId;
  final bool autorizado;

  /// `estatus_aplicar_nomina`: las incidencias del empleado ya se enviaron a
  /// la nómina del periodo.
  final bool incidenciasEnviadas;
  final bool diaBloqueado;
  final bool registroBiometrico;
  final String comentario;

  /// Como viene del API, p. ej. "12/15/2026 2:31:47 PM".
  final String fechaAsistencia;
  final String fechaSalida;

  /// Valor del día: A, F, I, V o D (null si no hay registro).
  final String? valorDia;

  /// URL de la foto de asistencia del día (null si no se ha tomado).
  final String? rutaFotoDia;
  final Uint8List? foto;

  const AsistenciaEmpleado({
    required this.empleadoId,
    required this.empresaId,
    required this.sucursalId,
    required this.nombreCompleto,
    required this.centroCosto,
    required this.departamento,
    required this.puesto,
    required this.contratoId,
    required this.nominaId,
    required this.incidenciaId,
    required this.asistenciaId,
    required this.autorizado,
    required this.incidenciasEnviadas,
    required this.diaBloqueado,
    required this.registroBiometrico,
    required this.comentario,
    required this.fechaAsistencia,
    required this.fechaSalida,
    this.valorDia,
    this.rutaFotoDia,
    this.foto,
  });

  /// Columna "Estatus nómina": el empleado está en la nómina seleccionada.
  bool get nominaActiva => nominaId != 0;

  /// Columna "Estatus trabajador": tiene contrato vigente.
  bool get trabajadorVigente => contratoId != 0;

  /// Columna "Incidencia": "Enviada" cuando las incidencias del empleado ya
  /// se enviaron a la nómina del periodo; si no, "Pendiente".
  String get incidenciaTexto => incidenciasEnviadas ? 'Enviada' : 'Pendiente';

  /// Columna "Asistencia".
  String get asistenciaTexto => valorDia ?? '';

  bool get tieneFoto => rutaFotoDia != null && rutaFotoDia!.isNotEmpty;

  /// Tiene contrato: se le puede mover de centro de costo.
  bool get puedeMoverCentroCosto => contratoId > 0;
}
