/// Error con un mensaje listo para mostrarse al usuario.
class CustomError implements Exception {
  final String message;

  CustomError(this.message);

  @override
  String toString() => message;
}

/// El API rechazó el token (401/403): hay que volver a iniciar sesión.
class SessionExpired implements Exception {}
