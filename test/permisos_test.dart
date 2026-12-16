import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_asistencia/features/asistencia/domain/domain.dart';
import 'package:sistema_asistencia/features/asistencia/infrastructure/mappers/permisos_mapper.dart';

void main() {
  test('Roles del usuario: solo los de la empresa o sin empresa', () {
    final roles = PermisosMapper.rolesDeEmpresa([
      {'id': 1, 'rol': {'id': 1}, 'empresa': {'id': 1}},
      {'id': 2, 'rol': {'id': 5}, 'empresa': {'id': 2}},
      {'id': 3, 'rol': {'id': 7}, 'empresa': null},
    ], 1);
    expect(roles, [1, 7]);
  });

  test('Permisos de asistencia a partir de los tags del rol', () {
    final permisos = PermisosAsistencia(PermisosMapper.tags([
      {
        'modulo': {'tag': 'M_ASISTENCIA'},
        'accion': {'tag': 'M_ASISTENCIA_REGISTRAR_DIARIA'},
      },
      {
        'modulo': {'tag': 'M_ASISTENCIA'},
        'accion': {'tag': 'M_ASISTENCIA_AUTORIZAR'},
      },
      {
        'modulo': {'tag': 'M_HISTORIAL'},
        'accion': {'tag': 'M_HISTORIAL_CONSULTAR'},
      },
    ]));
    expect(permisos.registrar, isTrue);
    expect(permisos.autorizar, isTrue);
    expect(permisos.enviarNomina, isFalse);
    expect(permisos.editarHora, isFalse);
    expect(permisos.moverCentroCosto, isFalse);
    expect(PermisosAsistencia.ninguno.registrar, isFalse);
  });
}
