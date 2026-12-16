import '../../domain/domain.dart';

class EmpresaMapper {
  static Empresa jsonToEntity(Map<String, dynamic> json) => Empresa(
        id: json['id'] as int,
        razonSocial: (json['razonSocial'] ?? '') as String,
        nombreComercial: (json['nombreComercial'] ?? '') as String,
        rfc: (json['rfc'] ?? '') as String,
        corporativoId: (json['corporativo'] as Map?)?['id'] as int? ??
            json['corporativoId'] as int?,
        logoBase64: _nonEmpty(json['logoByte'] ?? json['logoBase64']),
      );

  static List<Empresa> fromJsonList(dynamic data) {
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(jsonToEntity)
        .toList();
  }

  /// Empresa guardada localmente junto con la sesión.
  static Map<String, dynamic> toCacheJson(Empresa empresa) => {
        'id': empresa.id,
        'razonSocial': empresa.razonSocial,
        'nombreComercial': empresa.nombreComercial,
        'rfc': empresa.rfc,
        'corporativoId': empresa.corporativoId,
        'logoBase64': empresa.logoBase64,
      };

  static String? _nonEmpty(dynamic value) =>
      value is String && value.isNotEmpty ? value : null;
}
