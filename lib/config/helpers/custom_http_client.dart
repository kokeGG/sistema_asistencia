import 'dart:io';
import 'package:http/io_client.dart';

class CustomHttpClient {
  static final CustomHttpClient _instance = CustomHttpClient._internal();
  late final IOClient _client;

  factory CustomHttpClient() {
    return _instance;
  }

  CustomHttpClient._internal() {
    final HttpClient httpClient = HttpClient();

    // ⚠️ Desactiva la validación SSL solo en desarrollo
    httpClient.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;

    _client = IOClient(httpClient);
  }

  /// Obtén la instancia global de IOClient
  IOClient get client => _client;
}
