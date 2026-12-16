import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../config/constants/environment.dart';
import '../../domain/domain.dart';
import '../infrastructure.dart';

class AuthDataSourceImpl extends AuthDataSource {
  late final Dio dio;

  AuthDataSourceImpl() {
    dio = Dio(BaseOptions(
      baseUrl: Environment.apiUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ));
  }

  @override
  Future<User> login(String email, String password) async {
    try {
      final response = await dio.post(
        '/Auth',
        data: {'email': email, 'pass': password},
      );

      final data = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;

      if (data is! Map<String, dynamic> ||
          data['token'] == null ||
          data['usuario'] == null) {
        throw CustomError(
            _serverMessage(data) ?? 'Usuario o contraseña incorrectos');
      }

      return UserMapper.userJsonToEntity(data, email: email);
    } on CustomError {
      rethrow;
    } on DioException catch (e) {
      final serverMessage = _serverMessage(e.response?.data);
      if (serverMessage != null) throw CustomError(serverMessage);

      final status = e.response?.statusCode;
      if (status == 400 || status == 401 || status == 404) {
        throw CustomError('Usuario o contraseña incorrectos');
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw CustomError(
            'No fue posible conectar con el servidor. Revisa tu conexión a internet e inténtalo de nuevo.');
      }

      throw CustomError('Ocurrió un error inesperado');
    } catch (_) {
      throw CustomError('Ocurrió un error inesperado');
    }
  }

  /// Extrae el mensaje de error que manda el servidor, si viene alguno.
  String? _serverMessage(dynamic data) {
    if (data is Map) {
      final message = data['Message'] ?? data['message'] ?? data['title'];
      if (message is String && message.trim().isNotEmpty) return message;
    }
    // ASP.NET devuelve texto plano en BadRequest("...") / Unauthorized("...").
    if (data is String) {
      final text = data.trim();
      if (text.isNotEmpty && text.length <= 200 && !text.startsWith('<')) {
        return text;
      }
    }
    return null;
  }
}
