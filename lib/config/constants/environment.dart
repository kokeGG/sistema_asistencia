import 'package:flutter_dotenv/flutter_dotenv.dart';

class Environment {

  static initEnvironment() async {
    await dotenv.load(fileName: '.env');
  }

  /// URL base del API. Se lee de `.env` (clave `API_URL`).
  static String get apiUrl =>
      dotenv.env['API_URL'] ?? 'No está configurado el API_URL';

  /// Endpoint del hub de SignalR para el chat.
  static String get chatHubUrl => '$apiUrl/chatHub';
}
