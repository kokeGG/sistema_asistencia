import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/asistencia/presentation/screens/asistencia_screen.dart';
import '../../features/auth/auth.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/empresa/presentation/screens/empresa_screen.dart';
import 'app_router_notifier.dart';

final goRouterProvider = Provider((ref) {
  final goRouterNotifier = ref.read(goRouterNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: goRouterNotifier,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const CheckAuthStatusScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/empresa',
        builder: (context, state) => const EmpresaScreen(),
      ),
      GoRoute(
        path: '/asistencia',
        builder: (context, state) => const AsistenciaScreen(),
      ),
    ],
    redirect: (context, state) {
      final isGoingTo = state.matchedLocation;
      final authStatus = goRouterNotifier.authStatus;

      if (authStatus == AuthStatus.checking) {
        return isGoingTo == '/splash' ? null : '/splash';
      }

      if (authStatus == AuthStatus.notAuthenticated) {
        return isGoingTo == '/login' ? null : '/login';
      }

      // Autenticado sin empresa: primero hay que elegirla.
      if (!goRouterNotifier.hasEmpresa) {
        return isGoingTo == '/empresa' ? null : '/empresa';
      }

      // Autenticado con empresa: /empresa queda disponible para cambiarla.
      if (isGoingTo == '/splash' || isGoingTo == '/login') return '/asistencia';
      return null;
    },
  );
});
