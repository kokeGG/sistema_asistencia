import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/infrastructure/errors/auth_errors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Ejecuta una petición al API y, si el token ya no es válido, cierra la
/// sesión para que el router regrese al login.
Future<T> withSessionGuard<T>(Ref ref, Future<T> Function() request,
    {required T onExpired}) async {
  try {
    return await request();
  } on SessionExpired {
    await ref
        .read(authProvider.notifier)
        .logout('Tu sesión expiró. Inicia sesión de nuevo.');
    return onExpired;
  }
}
