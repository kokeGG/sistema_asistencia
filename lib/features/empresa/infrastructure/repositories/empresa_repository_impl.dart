import '../../domain/domain.dart';

class EmpresaRepositoryImpl extends EmpresaRepository {
  final EmpresaDataSource dataSource;

  EmpresaRepositoryImpl(this.dataSource);

  @override
  Future<List<Empresa>> getEmpresas() => dataSource.getEmpresas();
}
