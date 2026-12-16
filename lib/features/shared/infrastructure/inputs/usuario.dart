import 'package:formz/formz.dart';

enum UsuarioError { empty }

/// Campo "Usuario" del login. Solo se exige que no esté vacío: el API recibe
/// el valor en la propiedad `email` y es quien valida las credenciales.
class Usuario extends FormzInput<String, UsuarioError> {
  const Usuario.pure() : super.pure('');
  const Usuario.dirty(super.value) : super.dirty();

  String? get errorMessage {
    if (isValid || isPure) return null;
    if (displayError == UsuarioError.empty) return 'El campo es requerido';
    return null;
  }

  @override
  UsuarioError? validator(String value) {
    if (value.trim().isEmpty) return UsuarioError.empty;
    return null;
  }
}
