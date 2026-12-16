import '../domain.dart';

abstract class EmpresaDataSource {
  Future<List<Empresa>> getEmpresas();
}
