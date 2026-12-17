import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../config/theme/app_colors.dart';
import '../../domain/domain.dart';
import '../providers/asistencia_toolbar_provider.dart';

/// Resultado de la ventana "Foto para asistencia".
class FotoAsistencia {
  final String base64;
  final String comentario;

  const FotoAsistencia(this.base64, this.comentario);
}

/// Ventana "Foto para asistencia": tomar foto con la cámara + comentario.
Future<FotoAsistencia?> mostrarTomarFoto(BuildContext context, String nombre) {
  return showDialog<FotoAsistencia>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _TomarFotoDialog(nombre: nombre),
  );
}

class _TomarFotoDialog extends StatefulWidget {
  final String nombre;

  const _TomarFotoDialog({required this.nombre});

  @override
  State<_TomarFotoDialog> createState() => _TomarFotoDialogState();
}

class _TomarFotoDialogState extends State<_TomarFotoDialog> {
  final _comentario = TextEditingController();
  Uint8List? _foto;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Igual que la web: la cámara se abre al mostrar la ventana.
    WidgetsBinding.instance.addPostFrameCallback((_) => _tomarFoto());
  }

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  Future<void> _tomarFoto() async {
    try {
      final archivo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1280,
        imageQuality: 70,
      );
      if (archivo == null) return;
      final bytes = await archivo.readAsBytes();
      if (!mounted) return;
      setState(() {
        _foto = bytes;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No fue posible abrir la cámara. Revisa los permisos de la app.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Foto para asistencia', style: TextStyle(fontSize: 16)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.nombre,
              style: const TextStyle(fontSize: 13, color: AppColors.textSub),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _tomarFoto,
              child: Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  color: AppColors.surface,
                ),
                child: _foto != null
                    ? Image.memory(_foto!, fit: BoxFit.contain)
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.photo_camera_outlined,
                            size: 40,
                            color: AppColors.textSub,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Toca para tomar la foto',
                            style: TextStyle(color: AppColors.textSub),
                          ),
                        ],
                      ),
              ),
            ),
            if (_foto != null)
              TextButton.icon(
                onPressed: _tomarFoto,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Tomar otra'),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _comentario,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Comentario'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCELAR'),
        ),
        TextButton(
          onPressed: _foto == null
              ? null
              : () => Navigator.pop(
                  context,
                  FotoAsistencia(base64Encode(_foto!), _comentario.text.trim()),
                ),
          child: const Text('ACEPTAR'),
        ),
      ],
    );
  }
}

/// Muestra la foto de asistencia tomada (ícono de la persona).
Future<void> mostrarFoto(BuildContext context, String url, String nombre) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(nombre, style: const TextStyle(fontSize: 15)),
      contentPadding: const EdgeInsets.all(12),
      content: InteractiveViewer(
        child: Image.network(
          url,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const SizedBox(
                  height: 200,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
          errorBuilder: (_, _, _) => const SizedBox(
            height: 120,
            child: Center(
              child: Text(
                'No fue posible cargar la foto',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CERRAR'),
        ),
      ],
    ),
  );
}

/// Ventana "Hora asistencia": elegir la nueva hora de entrada.
Future<TimeOfDay?> mostrarEditarHora(BuildContext context) {
  return showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
    helpText: 'Hora entrada',
    cancelText: 'CANCELAR',
    confirmText: 'ACEPTAR',
  );
}

/// Confirmación antes de una acción masiva. Regresa true si se acepta.
Future<bool> mostrarConfirmacion(
  BuildContext context,
  String titulo,
  String mensaje,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('CANCELAR'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('ACEPTAR'),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Ventana "Mover de centro de costo". Regresa el id de la sucursal elegida.
Future<int?> mostrarCambiarCentroCosto(
  BuildContext context,
  AsistenciaEmpleado empleado,
) {
  return showDialog<int>(
    context: context,
    builder: (_) => _CentroCostoDialog(empleado: empleado),
  );
}

class _CentroCostoDialog extends ConsumerStatefulWidget {
  final AsistenciaEmpleado empleado;

  const _CentroCostoDialog({required this.empleado});

  @override
  ConsumerState<_CentroCostoDialog> createState() => _CentroCostoDialogState();
}

class _CentroCostoDialogState extends ConsumerState<_CentroCostoDialog> {
  late int? _sucursalId = widget.empleado.sucursalId;

  @override
  Widget build(BuildContext context) {
    final sucursales = ref.watch(sucursalesProvider);

    return AlertDialog(
      title: const Text('Mover de centro de costo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.empleado.nombreCompleto,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            'Actual: ${widget.empleado.centroCosto.isEmpty ? '--' : widget.empleado.centroCosto}',
            style: const TextStyle(fontSize: 13, color: AppColors.textSub),
          ),
          const SizedBox(height: 16),
          sucursales.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(
              e.toString(),
              style: const TextStyle(color: AppColors.error),
            ),
            data: (lista) {
              final valor = lista.any((s) => s.id == _sucursalId)
                  ? _sucursalId
                  : null;
              return DropdownButtonFormField<int>(
                initialValue: valor,
                isExpanded: true,
                // Sin style explícito Flutter usa titleMedium (30px bold).
                style: const TextStyle(fontSize: 14, color: AppColors.text),
                menuMaxHeight: 360,
                borderRadius: BorderRadius.circular(8),
                icon: const Icon(Icons.keyboard_arrow_down),
                hint: const Text(
                  'Selecciona un centro de costo',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                decoration: InputDecoration(
                  labelText: 'Nuevo centro de costo',
                  labelStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.appBar,
                      width: 2,
                    ),
                  ),
                ),
                // En el campo cerrado: una línea con elipsis.
                selectedItemBuilder: (context) => [
                  for (final s in lista)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        s.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                // En el listado: nombre completo y palomita en el actual.
                items: [
                  for (final s in lista)
                    DropdownMenuItem(
                      value: s.id,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.nombre,
                              style: TextStyle(
                                fontWeight: s.id == widget.empleado.sucursalId
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (s.id == widget.empleado.sucursalId)
                            const Icon(
                              Icons.check,
                              size: 18,
                              color: AppColors.appBar,
                            ),
                        ],
                      ),
                    ),
                ],
                onChanged: (id) => setState(() => _sucursalId = id),
              );
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCELAR'),
        ),
        TextButton(
          onPressed: _sucursalId == null
              ? null
              : () => Navigator.pop(context, _sucursalId),
          child: const Text('ACEPTAR'),
        ),
      ],
    );
  }
}
