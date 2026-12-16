import 'package:formz/formz.dart';

enum PasswordError { empty }

class Password extends FormzInput<String, PasswordError> {
  const Password.pure() : super.pure('');
  const Password.dirty(super.value) : super.dirty();

  String? get errorMessage {
    if (isValid || isPure) return null;
    if (displayError == PasswordError.empty) return 'El campo es requerido';
    return null;
  }

  @override
  PasswordError? validator(String value) {
    if (value.trim().isEmpty) return PasswordError.empty;
    return null;
  }
}
