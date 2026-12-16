/// Nómina abierta de la empresa (GET Nomina/Open/{idEmpresa}).
class Nomina {
  final int id;
  final String descripcion;
  final DateTime fechaInicio;
  final DateTime fechaFin;

  /// `nominaCatalogo.controlAsistenciaMensual`: la asistencia se puede tomar
  /// hasta el último día del mes, no solo hasta el fin del periodo.
  final bool controlAsistenciaMensual;

  const Nomina({
    required this.id,
    required this.descripcion,
    required this.fechaInicio,
    required this.fechaFin,
    this.controlAsistenciaMensual = false,
  });

  /// Último día en que se puede registrar asistencia para esta nómina.
  DateTime get fechaLimiteAsistencia => controlAsistenciaMensual
      ? DateTime(fechaInicio.year, fechaInicio.month + 1, 0)
      : fechaFin;

  /// Misma validación que la web antes de registrar, tomar foto, etc.
  bool permiteFecha(DateTime fecha) {
    final dia = DateTime(fecha.year, fecha.month, fecha.day);
    final inicio = DateTime(
      fechaInicio.year,
      fechaInicio.month,
      fechaInicio.day,
    );
    final limite = fechaLimiteAsistencia;
    final fin = DateTime(limite.year, limite.month, limite.day);
    return !dia.isBefore(inicio) && !dia.isAfter(fin);
  }
}
