import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_asistencia/features/asistencia/domain/domain.dart';
import 'package:sistema_asistencia/features/asistencia/infrastructure/mappers/asistencia_empleado_mapper.dart';
import 'package:sistema_asistencia/features/asistencia/infrastructure/mappers/asistencia_escritura_mapper.dart';
import 'package:sistema_asistencia/features/asistencia/presentation/helpers/reporte_asistencia_pdf.dart';
import 'package:sistema_asistencia/features/asistencia/presentation/providers/asistencia_filtros.dart';

void main() {
  final nomina = Nomina(
    id: 106,
    descripcion: 'Prueba',
    fechaInicio: DateTime(2026, 12, 14),
    fechaFin: DateTime(2026, 12, 20),
  );

  // Fila real de GET AsistenciaEmpleado con asistencia ya registrada.
  final maria = AsistenciaEmpleadoMapper.jsonToEntity({
    'empleado_id': 1,
    'sucursal_id': 1,
    'sucursal_nombre': 'Edificio Madero',
    'contrato_id': 4,
    'nombre': 'MARIA OLIVIA',
    'apellidoPaterno': 'MARTINEZ',
    'apellidoMaterno': 'SAGAZ',
    'empresa_id': 8,
    'nomina_id': 0,
    'asistencia_id': 266,
    'valor_dia': 'A',
    'estatus_autorizacion': false,
    'estatus_aplicar_nomina': false,
    'ruta_foto_dia': null,
    'fecha_asistencia': '12/15/2026 2:31:47 PM',
    'fecha_salida': '',
    'estatus_dia_bloqueado': false,
    'comentario': '--',
    'asistencia_biometrico': false,
  });

  test('Doble toque rota A → F → I → V → D → A; sin valor empieza en A', () {
    expect(siguienteValorDia(null), 'A');
    expect(siguienteValorDia(''), 'A');
    expect(siguienteValorDia('A'), 'F');
    expect(siguienteValorDia('F'), 'I');
    expect(siguienteValorDia('I'), 'V');
    expect(siguienteValorDia('V'), 'D');
    expect(siguienteValorDia('D'), 'A');
  });

  test('Solo se permite modificar dentro del periodo de la nómina', () {
    expect(nomina.permiteFecha(DateTime(2026, 12, 14)), isTrue);
    expect(nomina.permiteFecha(DateTime(2026, 12, 20, 18)), isTrue);
    expect(nomina.permiteFecha(DateTime(2026, 12, 13)), isFalse);
    expect(nomina.permiteFecha(DateTime(2026, 12, 21)), isFalse);
  });

  test('Con control de asistencia mensual se permite hasta fin de mes', () {
    final mensual = Nomina(
      id: 1,
      descripcion: 'Mensual',
      fechaInicio: DateTime(2026, 10, 16),
      fechaFin: DateTime(2026, 10, 31),
      controlAsistenciaMensual: true,
    );
    expect(mensual.fechaLimiteAsistencia, DateTime(2026, 10, 31));
    final febrero = Nomina(
      id: 2,
      descripcion: 'Feb',
      fechaInicio: DateTime(2026, 2, 1),
      fechaFin: DateTime(2026, 2, 7),
      controlAsistenciaMensual: true,
    );
    expect(febrero.permiteFecha(DateTime(2026, 2, 28)), isTrue);
    expect(febrero.permiteFecha(DateTime(2026, 3, 1)), isFalse);
  });

  test('Mapper lee el registro existente', () {
    expect(maria.asistenciaId, 266);
    expect(maria.valorDia, 'A');
    expect(maria.empresaId, 8);
    expect(maria.sucursalId, 1);
    expect(maria.tieneFoto, isFalse);
    expect(maria.fechaAsistencia, '12/15/2026 2:31:47 PM');
    expect(maria.puedeMoverCentroCosto, isTrue);
  });

  test('Registro manda los mismos campos que la web con el siguiente valor', () {
    final body = AsistenciaEscrituraMapper.registro(maria,
        nomina: nomina, fecha: DateTime(2026, 12, 15), valorDia: 'F');
    expect(body, {
      'empleadoId': 1,
      'sucursalId': 1,
      'valorDia': 'F',
      'fechaInicio': '2026-12-14',
      'fechaFin': '2026-12-20',
      'estatusAutorizacion': false,
      'estatusAplicarNomina': false,
      'rutaFotoDia': null,
      'estatusDiaBloqueado': false,
      'fechaAsistencia': '2026-12-15',
      'empresaId': 8,
      'biometrico': false,
    });
  });

  test('Foto y hora incluyen el id del registro', () {
    final foto = AsistenciaEscrituraMapper.foto(maria,
        nomina: nomina,
        fecha: DateTime(2026, 12, 15),
        fotoBase64: 'AAAA',
        comentario: 'Llegó en obra');
    expect(foto['id'], 266);
    expect(foto['foto'], 'data:image/jpeg;base64,AAAA');
    expect(foto['comentario'], 'Llegó en obra');

    final hora = AsistenciaEscrituraMapper.hora(maria,
        nomina: nomina,
        fecha: DateTime(2026, 12, 15),
        hora: DateTime(2026, 12, 15, 14, 5));
    expect(hora['id'], 266);
    expect(hora['hora'], '02:05 PM');
  });

  final sinRegistro = AsistenciaEmpleadoMapper.jsonToEntity({
    'empleado_id': 2,
    'sucursal_id': 3,
    'contrato_id': 0,
    'nombre': 'JUAN',
    'empresa_id': 8,
    'nomina_id': 106,
    'asistencia_id': 0,
    'valor_dia': '',
  });

  test('Salida manda id del registro y la fecha del día', () {
    final body = AsistenciaEscrituraMapper.salida(maria,
        nomina: nomina, fecha: DateTime(2026, 12, 15));
    expect(body['id'], 266);
    expect(body['fechaSalida'], '2026-12-15');
    expect(body['fechaAsistencia'], '2026-12-15');
    expect(body['valorDia'], 'A');
  });

  test('Descanso solo para empleados sin valor del día, con "D"', () {
    expect(sinValorDia([maria, sinRegistro]), [sinRegistro]);
    final lista = AsistenciaEscrituraMapper.descansos([maria, sinRegistro],
        nomina: nomina, fecha: DateTime(2026, 12, 15));
    expect(lista, hasLength(1));
    expect(lista.first['empleadoId'], 2);
    expect(lista.first['valorDia'], 'D');
    expect(lista.first['biometrico'], false);
  });

  test('Autorizar toma registros con asistencia no autorizados', () {
    expect(idsPorAutorizar([maria, sinRegistro]), [266]);
  });

  test('Incidencias: nómina activa, autorizado y no enviado', () {
    AsistenciaEmpleado fila(Map<String, dynamic> extra) =>
        AsistenciaEmpleadoMapper.jsonToEntity({
          'empleado_id': 5,
          'sucursal_id': 1,
          'contrato_id': 9,
          'nomina_id': 106,
          'asistencia_id': 300,
          'incidencia_id': 7,
          'estatus_autorizacion': true,
          'estatus_aplicar_nomina': false,
          ...extra,
        });
    final lista = AsistenciaEscrituraMapper.incidencias([
      fila({}),
      fila({'nomina_id': 0}),
      fila({'estatus_autorizacion': false}),
      fila({'estatus_aplicar_nomina': true}),
      fila({'asistencia_id': 0}),
    ]);
    expect(lista, [
      {
        'nominaId': 106,
        'contratoId': 9,
        'asistenciaId': 300,
        'incidenciaId': 7,
        'empleadoId': 5,
        'sucursalId': 1,
      }
    ]);
  });

  test('Contrato para cambio de centro de costo usa la nueva sucursal', () {
    final dto = AsistenciaEscrituraMapper.contratoConSucursal({
      'id': 4,
      'fechaInicio': '2024-01-01T00:00:00',
      'fechaFin': null,
      'cuentaBancaria': '123',
      'empleado': {'id': 1},
      'formaPago': {'id': 2},
      'banco': null,
      'sucursal': {'id': 1},
      'puesto': {'id': 6},
      'horas': 8,
    }, 5);
    expect(dto['id'], 4);
    expect(dto['empleadoId'], 1);
    expect(dto['formaPagoId'], 2);
    expect(dto['bancoId'], isNull);
    expect(dto['puestoId'], 6);
    expect(dto['sucursalId'], 5);
    expect(dto['horas'], 8);
  });

  test('Fila del reporte PDF tiene una celda por columna', () {
    final fila = filaReporte(maria);
    expect(fila, hasLength(columnasReporte.length));
    expect(fila[6], 'MARIA OLIVIA MARTINEZ SAGAZ');
    expect(fila[7], 'A');
  });
}
