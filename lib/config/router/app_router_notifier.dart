import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';

final goRouterNotifierProvider = Provider<GoRouterNotifier>((ref) {
  return GoRouterNotifier(ref);
});

/// Avisa a GoRouter cuando cambia el estado de autenticación o la empresa
/// elegida para que vuelva a evaluar el redirect.
class GoRouterNotifier extends ChangeNotifier {
  AuthStatus _authStatus;
  bool _hasEmpresa;

  GoRouterNotifier(Ref ref)
      : _authStatus = ref.read(authProvider).authStatus,
        _hasEmpresa = ref.read(authProvider).empresa != null {
    ref.listen<AuthState>(authProvider, (previous, next) {
      final hasEmpresa = next.empresa != null;
      if (next.authStatus == _authStatus && hasEmpresa == _hasEmpresa) return;

      _authStatus = next.authStatus;
      _hasEmpresa = hasEmpresa;
      notifyListeners();
    });
  }

  AuthStatus get authStatus => _authStatus;
  bool get hasEmpresa => _hasEmpresa;
}
