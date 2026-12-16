import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../../../empresa/domain/domain.dart';
import '../../../empresa/infrastructure/mappers/empresa_mapper.dart';
import '../../../shared/shared.dart';
import '../../domain/domain.dart';
import '../../infrastructure/infrastructure.dart';

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  static const _tokenKey = 'token';
  static const _cachedUserKey = 'cachedUser';
  static const _empresaKey = 'empresaSeleccionada';

  /// Tope total del login: pasado este tiempo se avisa al usuario en vez de
  /// dejar el botón cargando.
  static const _loginTimeout = Duration(seconds: 20);

  final AuthRepository _authRepository = AuthRepositoryImpl();
  final KeyValueStorageService _storage = KeyValueStorageServiceImpl();

  @override
  AuthState build() {
    Future.microtask(_checkAuthStatus);
    return const AuthState();
  }

  Future<void> loginUser(String email, String password) async {
    try {
      final user =
          await _authRepository.login(email, password).timeout(_loginTimeout);
      await _setLoggedUser(user);
    } on CustomError catch (e) {
      await logout(e.message);
    } on TimeoutException {
      await logout(
          'El servidor tardó demasiado en responder. Revisa tu conexión a internet e inténtalo de nuevo.');
    } catch (_) {
      await logout('No fue posible iniciar sesión. Inténtalo de nuevo.');
    }
  }

  /// Restaura la sesión guardada si el token sigue vigente.
  Future<void> _checkAuthStatus() async {
    final token = await _storage.getValue<String>(_tokenKey);
    if (token == null || _isTokenExpired(token)) {
      await logout();
      return;
    }

    final user = await _readCachedUser(token);
    if (user == null) {
      await logout();
      return;
    }

    state = AuthState(
      authStatus: AuthStatus.authenticated,
      user: user,
      empresa: await _readCachedEmpresa(),
    );
  }

  /// Guarda la empresa con la que el usuario va a trabajar.
  Future<void> seleccionarEmpresa(Empresa empresa) async {
    await _storage.setKeyValue<String>(
        _empresaKey, jsonEncode(EmpresaMapper.toCacheJson(empresa)));

    state = AuthState(
      authStatus: state.authStatus,
      user: state.user,
      empresa: empresa,
    );
  }

  Future<Empresa?> _readCachedEmpresa() async {
    try {
      final raw = await _storage.getValue<String>(_empresaKey);
      if (raw == null) return null;
      return EmpresaMapper.jsonToEntity(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  bool _isTokenExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (_) {
      return true; // token mal formado
    }
  }

  Future<User?> _readCachedUser(String token) async {
    try {
      final raw = await _storage.getValue<String>(_cachedUserKey);
      if (raw == null) return null;
      return UserMapper.fromCacheJson(
          jsonDecode(raw) as Map<String, dynamic>, token);
    } catch (_) {
      return null;
    }
  }

  Future<void> _setLoggedUser(User user) async {
    await Future.wait([
      _storage.setKeyValue<String>(_tokenKey, user.token),
      _storage.setKeyValue<String>(
          _cachedUserKey, jsonEncode(UserMapper.toCacheJson(user))),
      // Cada inicio de sesión vuelve a pedir la empresa.
      _storage.removeKey(_empresaKey),
    ]);

    state = AuthState(authStatus: AuthStatus.authenticated, user: user);
  }

  Future<void> logout([String? errorMessage]) async {
    await Future.wait([
      _storage.removeKey(_tokenKey),
      _storage.removeKey(_cachedUserKey),
      _storage.removeKey(_empresaKey),
    ]);

    state = AuthState(
      authStatus: AuthStatus.notAuthenticated,
      errorMessage: errorMessage ?? '',
    );
  }
}

enum AuthStatus { checking, authenticated, notAuthenticated }

class AuthState {
  final AuthStatus authStatus;
  final User? user;

  /// Empresa elegida después de iniciar sesión. Mientras sea null el router
  /// manda a la pantalla de selección de empresa.
  final Empresa? empresa;
  final String errorMessage;

  const AuthState({
    this.authStatus = AuthStatus.checking,
    this.user,
    this.empresa,
    this.errorMessage = '',
  });
}
