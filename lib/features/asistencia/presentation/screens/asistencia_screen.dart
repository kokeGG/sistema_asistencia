import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../shared/presentation/widgets/app_drawer.dart';
import '../providers/asistencia_providers.dart';
import '../widgets/asistencia_card.dart';
import '../widgets/asistencia_filtros_card.dart';
import '../widgets/asistencia_toolbar.dart';

const _titleStyle = TextStyle(
  color: Colors.white,
  fontSize: 18,
  fontWeight: FontWeight.w500,
);
const _subtitleStyle = TextStyle(color: Colors.white70, fontSize: 12);

/// Registro de asistencia: filtros + listado de empleados.
class AsistenciaScreen extends ConsumerWidget {
  const AsistenciaScreen({super.key});

  Future<void> _refrescar(WidgetRef ref) async {
    if (ref.read(nominasAbiertasProvider).hasError) {
      ref.invalidate(nominasAbiertasProvider);
    }
    try {
      ref.invalidate(asistenciasProvider);
      await ref.read(asistenciasProvider.future);
    } catch (_) {
      // El error se muestra en la lista.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final empresa = ref.watch(authProvider.select((s) => s.empresa));

    return Scaffold(
      backgroundColor: AppColors.bg,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Registro de asistencia', style: _titleStyle),
            if (empresa != null)
              Text(
                empresa.razonSocial,
                style: _subtitleStyle,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refrescar(ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Administra la asistencia de los trabajadores de la empresa',
                      style: TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSub,
                      ),
                    ),
                    SizedBox(height: 12),
                    AsistenciaFiltrosCard(),
                    SizedBox(height: 16),
                    AsistenciaToolbar(),
                    SizedBox(height: 8),
                    _Buscador(),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: _ListaAsistencia(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Buscador extends ConsumerWidget {
  const _Buscador();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(asistenciasFiltradasProvider).value?.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: ref.read(asistenciaFiltrosProvider.notifier).setBusqueda,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Buscar...',
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        if (total != null) ...[
          const SizedBox(height: 8),
          Text(
            'Mostrando $total ${total == 1 ? 'empleado' : 'empleados'}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSub),
          ),
        ],
      ],
    );
  }
}

class _ListaAsistencia extends ConsumerWidget {
  const _ListaAsistencia();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asistencias = ref.watch(asistenciasFiltradasProvider);

    return asistencias.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 32),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      error: (error, _) => SliverToBoxAdapter(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error),
            ),
            TextButton.icon(
              onPressed: () => ref.invalidate(asistenciasProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
      data: (empleados) {
        if (empleados.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 32),
              child: Center(
                child: Text(
                  'No hay empleados para mostrar',
                  style: TextStyle(color: AppColors.textSub),
                ),
              ),
            ),
          );
        }
        return SliverList.builder(
          itemCount: empleados.length,
          itemBuilder: (_, i) => AsistenciaCard(empleado: empleados[i]),
        );
      },
    );
  }
}
