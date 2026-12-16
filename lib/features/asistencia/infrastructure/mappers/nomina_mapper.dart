import '../../domain/domain.dart';

class NominaMapper {
  static Nomina jsonToEntity(Map<String, dynamic> json) => Nomina(
    id: json['id'] as int,
    descripcion: ((json['descripcion'] ?? '') as String).trim(),
    fechaInicio: DateTime.parse(json['fechaInicio'] as String),
    fechaFin: DateTime.parse(json['fechaFin'] as String),
    controlAsistenciaMensual:
        (json['nominaCatalogo'] as Map?)?['controlAsistenciaMensual'] == true,
  );

  static List<Nomina> fromJsonList(dynamic data) {
    if (data is! List) return [];
    return data.whereType<Map<String, dynamic>>().map(jsonToEntity).toList();
  }
}
