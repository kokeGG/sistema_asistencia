import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../helpers/reporte_asistencia_pdf.dart';
import '../providers/asistencia_providers.dart';
import '../providers/asistencia_toolbar_provider.dart';
import 'asistencia_dialogs.dart';

/// Botones superiores de la tabla web: autorizar, aplicar a nómina, aplicar
/// descanso, sincronizar y PDF.
class AsistenciaToolbar extends ConsumerWidget {
  const AsistenciaToolbar({super.key});

  void _mensaje(BuildContext context, ResultadoAccion r) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(r.mensaje),
          backgroundColor: r.ok ? AppColors.success : AppColors.error,
        ),
      );
  }

  /// Valida, pide confirmación y ejecuta.
  Future<void> _accion(
    BuildContext context, {
    required String? Function() validar,
    required String titulo,
    required String confirmacion,
    required Future<ResultadoAccion> Function() ejecutar,
  }) async {
    final error = validar();
    if (error != null) return _mensaje(context, ResultadoAccion.error(error));
    if (!await mostrarConfirmacion(context, titulo, confirmacion)) return;
    final resultado = await ejecutar();
    if (context.mounted) _mensaje(context, resultado);
  }

  Future<void> _pdf(BuildContext context, WidgetRef ref) async {
    final empleados = ref.read(asistenciasFiltradasProvider).value ?? const [];
    if (empleados.isEmpty) {
      return _mensaje(
        context,
        const ResultadoAccion.error('No hay empleados para el reporte.'),
      );
    }
    final fecha = ref.read(asistenciaFiltrosProvider).fecha;
    final bytes = await generarReporteAsistencia(
      empresa: ref.read(authProvider).empresa?.razonSocial ?? '',
      nomina: ref.read(nominaSeleccionadaProvider),
      fecha: fecha,
      empleados: empleados,
    );
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'reporte_asistencia_${DateFormat('yyyyMMdd').format(fecha)}.pdf',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ocupado = ref.watch(asistenciaToolbarProvider);
    final cargando = ref.watch(asistenciasProvider).isLoading;
    final toolbar = ref.read(asistenciaToolbarProvider.notifier);
    final deshabilitado = ocupado || cargando;
    final permisos = ref.watch(permisosProvider);
    final errorPermisos = ref.watch(permisosAsistenciaProvider).hasError;
    final fecha = DateFormat(
      'dd/MM/yyyy',
    ).format(ref.watch(asistenciaFiltrosProvider.select((f) => f.fecha)));

    Widget boton(IconData icon, String tooltip, VoidCallback onPressed) =>
        IconButton.filledTonal(
          tooltip: tooltip,
          icon: Icon(icon),
          onPressed: deshabilitado ? null : onPressed,
        );

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        if (permisos.autorizar)
          boton(
            Icons.flash_on,
            'Autorizar',
            () => _accion(
              context,
              validar: toolbar.validarAutorizar,
              titulo: 'Autorizar',
              confirmacion:
                  '¿Desea autorizar la asistencia del $fecha? Ya no podrá modificarse.',
              ejecutar: toolbar.autorizar,
            ),
          ),
        if (permisos.enviarNomina)
          boton(
            Icons.beenhere,
            'Aplicar a nómina',
            () => _accion(
              context,
              validar: toolbar.validarNomina,
              titulo: 'Aplicar a nómina',
              confirmacion:
                  '¿Esta seguro de enviar las incidencias?. Recuerde que solo se enviarán registros de trabajadores que se encuentren en una nómina activa y tengan la autorización',
              ejecutar: toolbar.enviarIncidencias,
            ),
          ),
        if (permisos.registrar)
          boton(
            Icons.airline_seat_flat,
            'Aplicar descanso',
            () => _accion(
              context,
              validar: toolbar.validarDescanso,
              titulo: 'Aplicar descanso',
              confirmacion:
                  '¿Desea aplicar descanso (D) el $fecha a los empleados que aún no tienen registro?',
              ejecutar: toolbar.aplicarDescanso,
            ),
          ),
        if (permisos.registrar)
          boton(
            Icons.autorenew,
            'Sincronizar',
            () => _accion(
              context,
              validar: () => null,
              titulo: 'Sincronizar',
              confirmacion:
                  '¿Desea sincronizar la asistencia del biométrico del $fecha?',
              ejecutar: toolbar.sincronizar,
            ),
          ),
        boton(Icons.picture_as_pdf, 'PDF', () => _pdf(context, ref)),
        if (errorPermisos)
          TextButton.icon(
            onPressed: () => ref.invalidate(permisosAsistenciaProvider),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('No se cargaron tus permisos. Reintentar'),
          ),
        if (ocupado) ...[
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
      ],
    );
  }
}
