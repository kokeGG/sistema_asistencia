import 'package:intl/intl.dart';

import '../../domain/domain.dart';

/// Arma el `AsistenciaEmpleadoEscrituraDto` con los mismos campos que manda
/// la web (asistencia.js) al registrar asistencia, tomar foto o editar hora.
class AsistenciaEscrituraMapper {
  static final _dia = DateFormat('yyyy-MM-dd');

  /// La web usa el timepicker de Materialize, que da la hora como "02:30 PM".
  static final _hora = DateFormat('hh:mm a', 'en_US');

  static Map<String, dynamic> base(
    AsistenciaEmpleado e, {
    required Nomina nomina,
    required DateTime fecha,
  }) => {
    'empleadoId': e.empleadoId,
    'sucursalId': e.sucursalId,
    'valorDia': e.valorDia,
    'fechaInicio': _dia.format(nomina.fechaInicio),
    'fechaFin': _dia.format(nomina.fechaFin),
    'estatusAutorizacion': e.autorizado,
    'estatusAplicarNomina': e.incidenciasEnviadas,
    'rutaFotoDia': e.rutaFotoDia,
    'estatusDiaBloqueado': e.diaBloqueado,
    'fechaAsistencia': _dia.format(fecha),
    'empresaId': e.empresaId,
    'biometrico': e.registroBiometrico,
  };

  static Map<String, dynamic> registro(
    AsistenciaEmpleado e, {
    required Nomina nomina,
    required DateTime fecha,
    required String valorDia,
  }) => {...base(e, nomina: nomina, fecha: fecha), 'valorDia': valorDia};

  static Map<String, dynamic> foto(
    AsistenciaEmpleado e, {
    required Nomina nomina,
    required DateTime fecha,
    required String fotoBase64,
    required String comentario,
  }) => {
    ...base(e, nomina: nomina, fecha: fecha),
    'id': e.asistenciaId,
    'biometrico': false,
    // Solo el base64, sin el prefijo "data:image/...;base64,": con el
    // prefijo el servidor responde 400 "Error interno del sistema".
    'foto': fotoBase64,
    'comentario': comentario,
  };

  static Map<String, dynamic> hora(
    AsistenciaEmpleado e, {
    required Nomina nomina,
    required DateTime fecha,
    required DateTime hora,
  }) => {
    ...base(e, nomina: nomina, fecha: fecha),
    'id': e.asistenciaId,
    'biometrico': false,
    'hora': _hora.format(hora),
  };

  /// Doble clic en "Fecha salida": la web manda la fecha del día y el
  /// servidor le pone la hora.
  static Map<String, dynamic> salida(
    AsistenciaEmpleado e, {
    required Nomina nomina,
    required DateTime fecha,
  }) => {
    ...base(e, nomina: nomina, fecha: fecha),
    'id': e.asistenciaId,
    'fechaSalida': _dia.format(fecha),
  };

  /// "Aplicar descanso": "D" a cada empleado que aún no tiene valor del día.
  static List<Map<String, dynamic>> descansos(
    List<AsistenciaEmpleado> empleados, {
    required Nomina nomina,
    required DateTime fecha,
  }) => empleados
      .where((e) => e.valorDia == null)
      .map(
        (e) => {
          ...base(e, nomina: nomina, fecha: fecha),
          'valorDia': 'D',
          'biometrico': false,
        },
      )
      .toList();

  /// "Aplicar a nómina": solo registros de trabajadores en una nómina activa,
  /// con autorización y que no se hayan enviado antes.
  static List<Map<String, dynamic>> incidencias(
    List<AsistenciaEmpleado> registros,
  ) => registros
      .where(
        (e) =>
            e.nominaActiva &&
            e.autorizado &&
            e.asistenciaId != 0 &&
            !e.incidenciasEnviadas,
      )
      .map(
        (e) => {
          'nominaId': e.nominaId,
          'contratoId': e.contratoId,
          'asistenciaId': e.asistenciaId,
          'incidenciaId': e.incidenciaId,
          'empleadoId': e.empleadoId,
          'sucursalId': e.sucursalId,
        },
      )
      .toList();

  static int? _id(dynamic value) => value is Map ? value['id'] as int? : null;

  /// `ContratoEscrituraDto` a partir de GET Contratos/{id}, con el nuevo
  /// centro de costo.
  static Map<String, dynamic> contratoConSucursal(
    Map<String, dynamic> contrato,
    int sucursalId,
  ) => {
    'id': contrato['id'],
    'fechaInicio': contrato['fechaInicio'],
    'fechaFin': contrato['fechaFin'],
    'cuentaBancaria': contrato['cuentaBancaria'],
    'empleadoId': _id(contrato['empleado']),
    'formaPagoId': _id(contrato['formaPago']),
    'bancoId': _id(contrato['banco']),
    'tipoContratoId': _id(contrato['tipoContrato']),
    'departamentoId': _id(contrato['departamento']),
    'puestoId': _id(contrato['puesto']),
    'sucursalId': sucursalId,
    'jornadaId': _id(contrato['jornada']),
    'turnoId': _id(contrato['turno']),
    'esquemaPagoId': _id(contrato['esquemaPago']),
    'baseCotizacionId': _id(contrato['baseCotizacion']),
    'tipoTrabajadorId': _id(contrato['tipoTrabajador']),
    'tipoJornadaId': _id(contrato['tipoJornada']),
    'tipoPensionId': _id(contrato['tipoPension']),
    'horas': contrato['horas'] ?? 0,
    'claveUbicacion': contrato['claveUbicacion'],
    'guia': contrato['guia'],
  };
}
