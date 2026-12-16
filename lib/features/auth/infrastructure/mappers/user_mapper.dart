import '../../domain/domain.dart';

class UserMapper {
  /// Respuesta de POST /Auth:
  /// `{ "usuario": { "id": 1, "name": "..." }, "token": "..." }`
  static User userJsonToEntity(Map<String, dynamic> json, {String email = ''}) {
    final usuario = json['usuario'] as Map<String, dynamic>;

    return User(
      id: usuario['id'] as int,
      name: (usuario['name'] ?? '') as String,
      email: email,
      token: json['token'] as String,
    );
  }

  /// Usuario guardado localmente para restaurar la sesión al abrir la app.
  static Map<String, dynamic> toCacheJson(User user) => {
        'id': user.id,
        'name': user.name,
        'email': user.email,
      };

  static User fromCacheJson(Map<String, dynamic> json, String token) => User(
        id: json['id'] as int,
        name: (json['name'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        token: token,
      );
}
