import '../domain.dart';

abstract class EmpresaRepository {
  Future<List<Empresa>> getEmpresas();
}
