import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../config/theme/app_colors.dart';
import '../../domain/domain.dart';
import '../providers/asistencia_providers.dart';

final _fechaCorta = DateFormat('dd/MM/yyyy');
final _fechaIso = DateFormat('yyyy-MM-dd');

const _inputStyle = TextStyle(fontSize: 14, color: AppColors.text);

InputDecoration _underline(String label) => InputDecoration(
  labelText: label,
  floatingLabelBehavior: FloatingLabelBehavior.always,
  labelStyle: const TextStyle(color: Colors.grey, fontSize: 13),
  contentPadding: const EdgeInsets.symmetric(vertical: 6),
  enabledBorder: const UnderlineInputBorder(
    borderSide: BorderSide(color: Colors.grey),
  ),
  focusedBorder: const UnderlineInputBorder(
    borderSide: BorderSide(color: AppColors.appBar, width: 2),
  ),
);

String nominaTexto(Nomina n) =>
    '${n.descripcion}: ${_fechaCorta.format(n.fechaInicio)} al ${_fechaCorta.format(n.fechaFin)}';

/// Filtros de la parte superior: nómina, check de empleados de la nómina,
/// estatus de empleado, periodo y fecha de asistencia.
class AsistenciaFiltrosCard extends ConsumerWidget {
  const AsistenciaFiltrosCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtros = ref.watch(asistenciaFiltrosProvider);
    final notifier = ref.read(asistenciaFiltrosProvider.notifier);
    final nomina = ref.watch(nominaSeleccionadaProvider);

    return Card(
      color: Colors.white,
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _NominaDropdown(),
            const SizedBox(height: 8),

            CheckboxListTile(
              value: filtros.soloEmpleadosNomina,
              onChanged: (v) => notifier.setSoloEmpleadosNomina(v ?? false),
              title: const Text(
                'Mostrar solamente empleados de la nómina',
                style: TextStyle(fontSize: 14, color: AppColors.textSub),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: AppColors.appBar,
            ),
            const SizedBox(height: 4),

            DropdownButtonFormField<EstatusEmpleadoFiltro>(
              initialValue: filtros.estatus,
              isExpanded: true,
              style: _inputStyle,
              decoration: _underline('Mostrar empleado con estatus:'),
              hint: const Text(
                'Selecciona tipo de empleado',
                style: _inputStyle,
              ),
              items: EstatusEmpleadoFiltro.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              onChanged: (v) {
                if (v != null) notifier.setEstatus(v);
              },
            ),
            const SizedBox(height: 16),

            if (nomina != null)
              Text(
                'Periodo de asistencia: ${_fechaIso.format(nomina.fechaInicio)} al ${_fechaIso.format(nomina.fechaFin)}',
                style: _inputStyle,
              ),
            const SizedBox(height: 16),

            InkWell(
              onTap: () async {
                final elegida = await showDatePicker(
                  context: context,
                  initialDate: filtros.fecha,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (elegida != null) notifier.setFecha(elegida);
              },
              child: InputDecorator(
                decoration: _underline('Fecha asistencia:').copyWith(
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textSub,
                  ),
                ),
                child: Text(
                  _fechaIso.format(filtros.fecha),
                  style: _inputStyle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NominaDropdown extends ConsumerWidget {
  const _NominaDropdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nominasAsync = ref.watch(nominasAbiertasProvider);
    final seleccionada = ref.watch(nominaSeleccionadaProvider);

    return nominasAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: LinearProgressIndicator(minHeight: 2),
      ),
      error: (error, _) => Row(
        children: [
          Expanded(
            child: Text(
              error.toString(),
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: () => ref.invalidate(nominasAbiertasProvider),
            child: const Text('Reintentar'),
          ),
        ],
      ),
      data: (nominas) {
        if (nominas.isEmpty) {
          return const Text(
            'No hay nóminas abiertas para esta empresa',
            style: TextStyle(color: AppColors.textSub, fontSize: 14),
          );
        }
        return DropdownButtonFormField<int>(
          // La key fuerza a reconstruir el campo cuando cambia la selección
          // por defecto (initialValue solo se lee al crearlo).
          key: ValueKey(seleccionada?.id),
          initialValue: seleccionada?.id,
          isExpanded: true,
          style: _inputStyle,
          menuMaxHeight: 420,
          decoration: _underline('Tomar asistencia para la nómina:'),
          // En el campo cerrado se muestra en una sola línea (con elipsis)…
          selectedItemBuilder: (context) => nominas
              .map(
                (n) => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    nominaTexto(n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          // …pero en el listado desplegado el texto se muestra completo,
          // ajustándose en varias líneas si es necesario.
          items: nominas
              .map(
                (n) => DropdownMenuItem(
                  value: n.id,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(nominaTexto(n), softWrap: true),
                  ),
                ),
              )
              .toList(),
          onChanged: (id) {
            final nomina = nominas.where((n) => n.id == id).firstOrNull;
            if (nomina != null) {
              ref.read(asistenciaFiltrosProvider.notifier).setNomina(nomina);
            }
          },
        );
      },
    );
  }
}
