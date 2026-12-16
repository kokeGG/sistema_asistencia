import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_asistencia/features/auth/infrastructure/mappers/user_mapper.dart';
import 'package:sistema_asistencia/features/shared/shared.dart';

void main() {
  test('UserMapper lee la respuesta de /Auth', () {
    final user = UserMapper.userJsonToEntity({
      'usuario': {'id': 1, 'name': 'Administrador Sistema Global'},
      'token': 'abc.def.ghi',
    }, email: 'admin@hotmail.com');

    expect(user.id, 1);
    expect(user.name, 'Administrador Sistema Global');
    expect(user.email, 'admin@hotmail.com');
    expect(user.token, 'abc.def.ghi');
  });

  test('Usuario y Password son requeridos', () {
    expect(const Usuario.dirty('  ').isValid, isFalse);
    expect(const Usuario.dirty('admin@hotmail.com').isValid, isTrue);
    expect(const Password.dirty('').isValid, isFalse);
    expect(const Password.dirty('Sicsa1963').isValid, isTrue);
  });
}
