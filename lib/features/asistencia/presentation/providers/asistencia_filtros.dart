import '../../domain/domain.dart';

/// Opciones de "Mostrar empleado con estatus".
enum EstatusEmpleadoFiltro {
  vigentes('Vigentes'),
  todos('Todos');

  final String label;
  const EstatusEmpleadoFiltro(this.label);
}

class AsistenciaFiltros {
  /// Nómina elegida por el usuario. Si es null se usa la primera abierta.
  final Nomina? nomina;
  final DateTime fecha;
  final bool soloEmpleadosNomina;
  final EstatusEmpleadoFiltro? estatus;
  final String busqueda;

  const AsistenciaFiltros({
    required this.fecha,
    this.nomina,
    this.soloEmpleadosNomina = false,
    this.estatus,
    this.busqueda = '',
  });

  AsistenciaFiltros copyWith({
    Nomina? nomina,
    DateTime? fecha,
    bool? soloEmpleadosNomina,
    EstatusEmpleadoFiltro? estatus,
    String? busqueda,
  }) => AsistenciaFiltros(
    nomina: nomina ?? this.nomina,
    fecha: fecha ?? this.fecha,
    soloEmpleadosNomina: soloEmpleadosNomina ?? this.soloEmpleadosNomina,
    estatus: estatus ?? this.estatus,
    busqueda: busqueda ?? this.busqueda,
  );
}

/// Filtros que se aplican en la app sobre lo que regresa el API:
/// - "Mostrar solamente empleados de la nómina": quita `nomina_id == 0`.
/// - Estatus "Vigentes": quita `contrato_id == 0`.
/// - Búsqueda por nombre, centro de costo, departamento, puesto o nómina.
List<AsistenciaEmpleado> aplicarFiltros(
  List<AsistenciaEmpleado> empleados,
  AsistenciaFiltros filtros,
) {
  final termino = filtros.busqueda.trim().toLowerCase();

  return empleados.where((e) {
    if (filtros.soloEmpleadosNomina && e.nominaId == 0) return false;
    if (filtros.estatus == EstatusEmpleadoFiltro.vigentes &&
        e.contratoId == 0) {
      return false;
    }
    if (termino.isEmpty) return true;

    return [
      e.nombreCompleto,
      e.centroCosto,
      e.departamento,
      e.puesto,
      e.nominaId.toString(),
    ].any((campo) => campo.toLowerCase().contains(termino));
  }).toList();
}

/// "Autorizar": registros con asistencia que aún no están autorizados.
List<int> idsPorAutorizar(List<AsistenciaEmpleado> empleados) => empleados
    .where((e) => e.asistenciaId != 0 && !e.autorizado)
    .map((e) => e.asistenciaId)
    .toList();

/// "Aplicar descanso": empleados que aún no tienen valor en el día.
List<AsistenciaEmpleado> sinValorDia(List<AsistenciaEmpleado> empleados) =>
    empleados.where((e) => e.valorDia == null).toList();
