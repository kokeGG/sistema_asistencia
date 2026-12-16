import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_asistencia/features/asistencia/infrastructure/mappers/asistencia_empleado_mapper.dart';
import 'package:sistema_asistencia/features/asistencia/infrastructure/mappers/nomina_mapper.dart';
import 'package:sistema_asistencia/features/asistencia/presentation/providers/asistencia_filtros.dart';

Map<String, dynamic> fila({
  required int empleadoId,
  required String nombre,
  int contratoId = 0,
  int nominaId = 0,
  String sucursal = '',
  dynamic aplicarNomina = false,
}) =>
    {
      'empleado_id': empleadoId,
      'sucursal_nombre': sucursal,
      'contrato_id': contratoId,
      'nombre': nombre,
      'apellidoPaterno': 'REYES ',
      'apellidoMaterno': 'HINOJOSA ',
      'nomina_id': nominaId,
      'incidencia_id': 0,
      'asistencia_id': 0,
      'valor_dia': null,
      'estatus_autorizacion': false,
      'estatus_aplicar_nomina': aplicarNomina,
      'asistencia_biometrico': false,
      'comentario': '--',
      'fecha_asistencia': '',
      'fecha_salida': '',
      'departamento': 'Obra',
      'puesto': 'Cabo',
      'empleado': {'foto': null, 'nombreCompleto': '$nombre  REYES  HINOJOSA '},
    };

void main() {
  final empleados = AsistenciaEmpleadoMapper.fromJsonList([
    fila(empleadoId: 1, nombre: 'MARIA', contratoId: 4, sucursal: 'Edificio Madero'),
    fila(empleadoId: 2, nombre: 'FELIX', contratoId: 26, nominaId: 105),
    fila(empleadoId: 3, nombre: 'EDUARDO'),
  ]);
  final hoy = DateTime(2026, 12, 15);

  test('Mapper de asistencia: nombre limpio y estatus derivados', () {
    final maria = empleados.first;
    expect(maria.nombreCompleto, 'MARIA REYES HINOJOSA');
    expect(maria.centroCosto, 'Edificio Madero');
    expect(maria.nominaActiva, isFalse); // Inactiva
    expect(maria.trabajadorVigente, isTrue); // Vigente
    expect(empleados[1].nominaActiva, isTrue); // Activa
    expect(empleados[2].trabajadorVigente, isFalse); // Suspendido
  });

  test('Incidencia: estatus_aplicar_nomina false/0 → Pendiente, true/1 → Enviada', () {
    final r = AsistenciaEmpleadoMapper.fromJsonList([
      fila(empleadoId: 1, nombre: 'A', aplicarNomina: false),
      fila(empleadoId: 2, nombre: 'B', aplicarNomina: true),
      fila(empleadoId: 3, nombre: 'C', aplicarNomina: 0),
      fila(empleadoId: 4, nombre: 'D', aplicarNomina: 1),
    ]);
    expect(r.map((e) => e.incidenciaTexto),
        ['Pendiente', 'Enviada', 'Pendiente', 'Enviada']);
  });

  test('Mapper de nóminas abiertas', () {
    final nominas = NominaMapper.fromJsonList([
      {
        'id': 105,
        'descripcion': 'Primera Nómina Septiembre',
        'fechaInicio': '2026-10-16T00:00:00',
        'fechaFin': '2026-10-31T00:00:00',
      }
    ]);
    expect(nominas.single.id, 105);
    expect(nominas.single.fechaInicio, DateTime(2026, 10, 16));
  });

  test('Check "solo empleados de la nómina" quita nomina_id == 0', () {
    final r = aplicarFiltros(
        empleados, AsistenciaFiltros(fecha: hoy, soloEmpleadosNomina: true));
    expect(r.map((e) => e.empleadoId), [2]);
  });

  test('Estatus "Vigentes" quita contrato_id == 0; "Todos" no filtra', () {
    final vigentes = aplicarFiltros(empleados,
        AsistenciaFiltros(fecha: hoy, estatus: EstatusEmpleadoFiltro.vigentes));
    expect(vigentes.map((e) => e.empleadoId), [1, 2]);

    final todos = aplicarFiltros(empleados,
        AsistenciaFiltros(fecha: hoy, estatus: EstatusEmpleadoFiltro.todos));
    expect(todos, hasLength(3));
  });

  test('Búsqueda por nombre o centro de costo, sin importar mayúsculas', () {
    expect(
        aplicarFiltros(empleados, AsistenciaFiltros(fecha: hoy, busqueda: 'felix'))
            .map((e) => e.empleadoId),
        [2]);
    expect(
        aplicarFiltros(
                empleados, AsistenciaFiltros(fecha: hoy, busqueda: 'madero'))
            .map((e) => e.empleadoId),
        [1]);
  });
}
