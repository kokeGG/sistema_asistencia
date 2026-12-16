import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_asistencia/features/empresa/infrastructure/mappers/empresa_mapper.dart';

void main() {
  final json = <String, dynamic>{
    'nombreComercial': 'Demo Consultoria',
    'razonSocial': 'ESCUELA KEMPER URGATE',
    'rfc': 'EKU9003173C9',
    'logoByte': 'iVBORw0KGgo=',
    'regimenFiscal': {'id': 1, 'codigo': '601'},
    'id': 1,
    'estatus': {'id': 1, 'nombre': 'Activo', 'enumerable': 1},
  };

  test('EmpresaMapper lee la respuesta de /Empresas', () {
    final empresas = EmpresaMapper.fromJsonList([json]);

    expect(empresas, hasLength(1));
    expect(empresas.first.id, 1);
    expect(empresas.first.razonSocial, 'ESCUELA KEMPER URGATE');
    expect(empresas.first.nombreComercial, 'Demo Consultoria');
    expect(empresas.first.rfc, 'EKU9003173C9');
    expect(empresas.first.logoBase64, 'iVBORw0KGgo=');
  });

  test('La empresa guardada en caché se restaura igual', () {
    final original = EmpresaMapper.jsonToEntity(json);
    final restaurada =
        EmpresaMapper.jsonToEntity(EmpresaMapper.toCacheJson(original));

    expect(restaurada.id, original.id);
    expect(restaurada.razonSocial, original.razonSocial);
    expect(restaurada.logoBase64, original.logoBase64);
  });
}
