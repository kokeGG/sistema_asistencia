
/// Lee las respuestas de GET Usuarios/{id}/Roles y GET Roles/{id}/Permisos.
class PermisosMapper {
  /// Roles del usuario en la empresa. Un rol sin empresa aplica a todas.
  static List<int> rolesDeEmpresa(dynamic data, int idEmpresa) {
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .where((r) {
          final empresa = (r['empresa'] as Map?)?['id'];
          return empresa == null || empresa == idEmpresa;
        })
        .map((r) => (r['rol'] as Map?)?['id'])
        .whereType<int>()
        .toSet()
        .toList();
  }

  /// Tags de las acciones permitidas al rol.
  static Set<String> tags(dynamic data) {
    if (data is! List) return const {};
    return data
        .whereType<Map>()
        .map((p) => (p['accion'] as Map?)?['tag'])
        .whereType<String>()
        .toSet();
  }
}
