import 'package:dio/dio.dart';

import '../../../shared/infrastructure/api/api_dio.dart';
import '../../domain/domain.dart';
import '../mappers/empresa_mapper.dart';

class EmpresaDataSourceImpl extends EmpresaDataSource {
  final Dio dio;

  EmpresaDataSourceImpl({required String accessToken})
      : dio = buildApiDio(accessToken: accessToken);

  @override
  Future<List<Empresa>> getEmpresas() async {
    try {
      final response = await dio.get('/Empresas');
      return EmpresaMapper.fromJsonList(response.data);
    } catch (e) {
      throw mapApiError(e, fallback: 'No fue posible cargar las empresas');
    }
  }
}
