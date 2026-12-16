import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Menú lateral (botón hamburguesa) de las pantallas principales.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final location = GoRouterState.of(context).matchedLocation;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.appBar),
            accountName: Text(authState.user?.name ?? ''),
            accountEmail: Text(authState.empresa?.razonSocial ?? ''),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: AppColors.appBar),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: const Text('Registro de asistencia'),
            selected: location == '/asistencia',
            onTap: () {
              Navigator.pop(context);
              context.go('/asistencia');
            },
          ),
          ListTile(
            leading: const Icon(Icons.business_outlined),
            title: const Text('Cambiar empresa'),
            onTap: () {
              Navigator.pop(context);
              context.push('/empresa');
            },
          ),
          const Spacer(),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Cerrar sesión',
                style: TextStyle(color: AppColors.error)),
            onTap: () => ref.read(authProvider.notifier).logout(),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
