import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../config/constants/environment.dart';
import '../../../auth/infrastructure/errors/auth_errors.dart';

/// Cliente Dio para el API con el token del usuario en cada petición.
Dio buildApiDio({required String accessToken}) => Dio(BaseOptions(
      baseUrl: Environment.apiUrl,
      headers: {'Authorization': 'Bearer $accessToken'},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ));

/// Convierte un error de Dio en un error para mostrar al usuario.
/// 401/403 → [SessionExpired], para mandar de vuelta al login.
Exception mapApiError(Object error, {required String fallback}) {
  if (error is SessionExpired || error is CustomError) return error as Exception;
  if (error is! DioException) return CustomError(fallback);

  final status = error.response?.statusCode;
  if (kDebugMode) {
    final req = error.requestOptions;
    debugPrint('[API ERROR] ${req.method} ${req.path} → $status');
    debugPrint('[API ERROR] respuesta: ${error.response?.data}');
    final body = req.data;
    if (body is Map) {
      // Body listo para pegar en Postman; la foto se recorta para no saturar
      // la consola (se indica su tamaño real).
      final copia = Map<String, dynamic>.from(body);
      final foto = copia['foto'];
      if (foto is String && foto.length > 80) {
        copia['foto'] = '${foto.substring(0, 60)}…(${foto.length} caracteres)';
      }
      debugPrint('[API ERROR] body: ${jsonEncode(copia)}');
    } else if (body != null) {
      debugPrint('[API ERROR] body: $body');
    }
  }
  if (status == 401 || status == 403) return SessionExpired();

  final data = error.response?.data;
  if (data is Map) {
    final message = data['Message'] ?? data['message'];
    if (message is String && message.trim().isNotEmpty) {
      return CustomError(message);
    }
  }

  if (error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.connectionError) {
    return CustomError(
        'No fue posible conectar con el servidor. Revisa tu conexión a internet e inténtalo de nuevo.');
  }
  return CustomError(fallback);
}
