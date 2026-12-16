import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:formz/formz.dart';

import '../../../shared/shared.dart';
import 'auth_provider.dart';

final loginFormProvider =
    NotifierProvider.autoDispose<LoginFormNotifier, LoginFormState>(
        LoginFormNotifier.new);

class LoginFormNotifier extends Notifier<LoginFormState> {
  @override
  LoginFormState build() => const LoginFormState();

  AuthNotifier get _authNotifier => ref.read(authProvider.notifier);

  void onUsuarioChanged(String value) {
    final usuario = Usuario.dirty(value);
    state = state.copyWith(
      usuario: usuario,
      isValid: Formz.validate([usuario, state.password]),
    );
  }

  void onPasswordChanged(String value) {
    final password = Password.dirty(value);
    state = state.copyWith(
      password: password,
      isValid: Formz.validate([state.usuario, password]),
    );
  }

  Future<void> onFormSubmit() async {
    if (state.isPosting) return;
    _touchEveryField();
    if (!state.isValid) return;

    state = state.copyWith(isPosting: true);
    try {
      await _authNotifier.loginUser(
          state.usuario.value.trim(), state.password.value);
    } finally {
      if (ref.mounted) state = state.copyWith(isPosting: false);
    }
  }

  void _touchEveryField() {
    final usuario = Usuario.dirty(state.usuario.value);
    final password = Password.dirty(state.password.value);

    state = state.copyWith(
      isFormPosted: true,
      usuario: usuario,
      password: password,
      isValid: Formz.validate([usuario, password]),
    );
  }
}

class LoginFormState {
  final bool isPosting;
  final bool isFormPosted;
  final bool isValid;
  final Usuario usuario;
  final Password password;

  const LoginFormState({
    this.isPosting = false,
    this.isFormPosted = false,
    this.isValid = false,
    this.usuario = const Usuario.pure(),
    this.password = const Password.pure(),
  });

  LoginFormState copyWith({
    bool? isPosting,
    bool? isFormPosted,
    bool? isValid,
    Usuario? usuario,
    Password? password,
  }) =>
      LoginFormState(
        isPosting: isPosting ?? this.isPosting,
        isFormPosted: isFormPosted ?? this.isFormPosted,
        isValid: isValid ?? this.isValid,
        usuario: usuario ?? this.usuario,
        password: password ?? this.password,
      );
}
