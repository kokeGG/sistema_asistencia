import 'dart:convert';
import 'dart:typed_data';

import '../../domain/domain.dart';

class AsistenciaEmpleadoMapper {
  static AsistenciaEmpleado jsonToEntity(Map<String, dynamic> json) {
    final empleado = json['empleado'] as Map<String, dynamic>?;

    return AsistenciaEmpleado(
      empleadoId: _int(json['empleado_id']),
      empresaId: _int(json['empresa_id']),
      sucursalId: _int(json['sucursal_id']),
      nombreCompleto: _nombreCompleto(json, empleado),
      centroCosto: _text(json['sucursal_nombre']),
      departamento: _text(json['departamento']),
      puesto: _text(json['puesto']),
      contratoId: _int(json['contrato_id']),
      nominaId: _int(json['nomina_id']),
      incidenciaId: _int(json['incidencia_id']),
      asistenciaId: _int(json['asistencia_id']),
      autorizado: json['estatus_autorizacion'] == true,
      incidenciasEnviadas: _bool(json['estatus_aplicar_nomina']),
      diaBloqueado: _bool(json['estatus_dia_bloqueado']),
      registroBiometrico: json['asistencia_biometrico'] == true,
      comentario: _text(json['comentario']),
      fechaAsistencia: _text(json['fecha_asistencia']),
      fechaSalida: _text(json['fecha_salida']),
      valorDia: _nonEmpty(json['valor_dia']),
      rutaFotoDia: _nonEmpty(json['ruta_foto_dia']),
      foto: _foto(empleado?['foto'] ?? json['foto_empleado']),
    );
  }

  static List<AsistenciaEmpleado> fromJsonList(dynamic data) {
    if (data is! List) return [];
    return data.whereType<Map<String, dynamic>>().map(jsonToEntity).toList();
  }

  static String _nombreCompleto(
    Map<String, dynamic> json,
    Map<String, dynamic>? empleado,
  ) {
    final nombre =
        empleado?['nombreCompleto'] ??
        '${json['nombre'] ?? ''} ${json['apellidoPaterno'] ?? ''} ${json['apellidoMaterno'] ?? ''}';
    // El API manda espacios dobles y al final ("ALEXIS ESTEBAN  REYES ").
    return (nombre as String).trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static int _int(dynamic value) => value is int ? value : 0;

  /// Acepta true/false o 1/0.
  static bool _bool(dynamic value) => value == true || value == 1;

  static String _text(dynamic value) => value is String ? value.trim() : '';

  static String? _nonEmpty(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static Uint8List? _foto(dynamic value) {
    if (value is! String || value.isEmpty) return null;
    try {
      return base64Decode(value);
    } catch (_) {
      return null;
    }
  }
}
