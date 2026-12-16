import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../shared/presentation/helpers/session_guard.dart';
import '../../domain/domain.dart';
import '../../infrastructure/datasources/empresa_datasource_impl.dart';
import '../../infrastructure/repositories/empresa_repository_impl.dart';

final empresaRepositoryProvider = Provider<EmpresaRepository>((ref) {
  final accessToken =
      ref.watch(authProvider.select((s) => s.user?.token)) ?? '';
  return EmpresaRepositoryImpl(
      EmpresaDataSourceImpl(accessToken: accessToken));
});

/// Empresas disponibles para elegir (GET /Empresas).
final empresasProvider = FutureProvider.autoDispose<List<Empresa>>((ref) {
  return withSessionGuard(
    ref,
    () => ref.watch(empresaRepositoryProvider).getEmpresas(),
    onExpired: const [],
  );
});
