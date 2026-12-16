import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/theme/app_colors.dart';
import '../../domain/domain.dart';
import '../providers/asistencia_acciones_provider.dart';
import '../providers/asistencia_providers.dart';
import 'asistencia_dialogs.dart';

/// Tarjeta con los datos y acciones de una fila de la tabla web de asistencia.
class AsistenciaCard extends ConsumerWidget {
  final AsistenciaEmpleado empleado;

  const AsistenciaCard({super.key, required this.empleado});

  void _mensaje(BuildContext context, String texto, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          backgroundColor: error ? AppColors.error : AppColors.success,
        ),
      );
  }

  void _resultado(BuildContext context, String? error, String exito) {
    if (!context.mounted) return;
    error == null
        ? _mensaje(context, exito)
        : _mensaje(context, error, error: true);
  }

  static const _sinPermisoRegistrar =
      'No tienes permiso para registrar asistencia.';

  bool _puedeRegistrar(BuildContext context, WidgetRef ref) {
    if (ref.read(permisosProvider).registrar) return true;
    _mensaje(context, _sinPermisoRegistrar, error: true);
    return false;
  }

  Future<void> _cambiarAsistencia(BuildContext context, WidgetRef ref) async {
    if (!_puedeRegistrar(context, ref)) return;
    final error = await ref
        .read(asistenciaAccionesProvider.notifier)
        .cambiarAsistencia(empleado);
    if (context.mounted) _resultado(context, error, 'Registro guardado');
  }

  Future<void> _tomarFoto(BuildContext context, WidgetRef ref) async {
    final acciones = ref.read(asistenciaAccionesProvider.notifier);
    final invalido = acciones.validarEdicion();
    if (invalido != null) return _mensaje(context, invalido, error: true);

    final foto = await mostrarTomarFoto(context, empleado.nombreCompleto);
    if (foto == null) return;
    final error = await acciones.guardarFoto(
      empleado,
      fotoBase64: foto.base64,
      comentario: foto.comentario,
    );
    if (context.mounted) _resultado(context, error, 'Foto guardada');
  }

  void _verFoto(BuildContext context) {
    if (!empleado.tieneFoto) {
      return _mensaje(context, 'El trabajador no tiene foto.', error: true);
    }
    mostrarFoto(context, empleado.rutaFotoDia!, empleado.nombreCompleto);
  }

  Future<void> _editarHora(BuildContext context, WidgetRef ref) async {
    final acciones = ref.read(asistenciaAccionesProvider.notifier);
    final invalido =
        acciones.validarEdicion() ??
        (empleado.asistenciaId == 0
            ? 'Primero registra la asistencia del empleado.'
            : null);
    if (invalido != null) return _mensaje(context, invalido, error: true);

    final hora = await mostrarEditarHora(context);
    if (hora == null) return;
    final error = await acciones.editarHora(empleado, hora);
    if (context.mounted) _resultado(context, error, 'Hora actualizada');
  }

  Future<void> _registrarSalida(BuildContext context, WidgetRef ref) async {
    if (!_puedeRegistrar(context, ref)) return;
    final error = await ref
        .read(asistenciaAccionesProvider.notifier)
        .registrarSalida(empleado);
    if (context.mounted) _resultado(context, error, 'Salida registrada');
  }

  Future<void> _moverCentroCosto(BuildContext context, WidgetRef ref) async {
    final sucursalId = await mostrarCambiarCentroCosto(context, empleado);
    if (sucursalId == null || !context.mounted) return;
    if (sucursalId == empleado.sucursalId) {
      return _mensaje(
        context,
        'El empleado ya está en ese centro de costo.',
        error: true,
      );
    }
    final error = await ref
        .read(asistenciaAccionesProvider.notifier)
        .cambiarCentroCosto(empleado, sucursalId);
    if (context.mounted) {
      _resultado(context, error, 'Centro de costo actualizado');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = empleado;
    final permisos = ref.watch(permisosProvider);
    final procesando = ref.watch(
      asistenciaAccionesProvider.select((s) => s.contains(e.empleadoId)),
    );
    final subtitulo = [
      e.departamento,
      e.puesto,
    ].where((s) => s.isNotEmpty).join(' · ');

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Avatar(empleado: e),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.nombreCompleto,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.text,
                        ),
                      ),
                      if (subtitulo.isNotEmpty)
                        Text(
                          subtitulo,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSub,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            _Dato(
              icon: Icons.apartment_outlined,
              label: 'Centro de costo',
              value: e.centroCosto.isEmpty ? '--' : e.centroCosto,
            ),
            _Dato(
              icon: Icons.receipt_long_outlined,
              label: 'Nómina',
              value: e.nominaId.toString(),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                e.nominaActiva
                    ? const _Etiqueta(
                        'Nómina activa',
                        AppColors.success,
                        AppColors.successBg,
                      )
                    : const _Etiqueta(
                        'Nómina inactiva',
                        AppColors.cancelled,
                        AppColors.cancelledBg,
                      ),
                e.trabajadorVigente
                    ? const _Etiqueta(
                        'Vigente',
                        AppColors.success,
                        AppColors.successBg,
                      )
                    : const _Etiqueta(
                        'Suspendido',
                        AppColors.error,
                        AppColors.errorBg,
                      ),
                e.autorizado
                    ? const _Etiqueta(
                        'Autorizado',
                        AppColors.pending,
                        AppColors.pendingBg,
                      )
                    : const _Etiqueta(
                        'No autorizado',
                        AppColors.cancelled,
                        AppColors.cancelledBg,
                      ),
                if (e.registroBiometrico)
                  const _Etiqueta(
                    'Biométrico',
                    AppColors.pending,
                    AppColors.pendingBg,
                  ),
              ],
            ),
            const Divider(height: 20),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _ValorDia(
                    valor: e.asistenciaTexto,
                    procesando: procesando,
                    onDoubleTap: () => _cambiarAsistencia(context, ref),
                  ),
                ),
                Expanded(child: _Columna('Incidencia', e.incidenciaTexto)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _Columna(
                    'Fecha asistencia',
                    _guion(e.fechaAsistencia),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onDoubleTap: procesando
                        ? null
                        : () => _registrarSalida(context, ref),
                    child: _Columna(
                      'Fecha salida (doble toque)',
                      _guion(e.fechaSalida),
                    ),
                  ),
                ),
              ],
            ),
            if (e.comentario.isNotEmpty && e.comentario != '--') ...[
              const SizedBox(height: 8),
              _Columna('Comentario', e.comentario),
            ],
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (e.puedeMoverCentroCosto && permisos.moverCentroCosto)
                  IconButton(
                    tooltip: 'Mover de centro de costo',
                    icon: const Icon(Icons.directions_run),
                    onPressed: procesando
                        ? null
                        : () => _moverCentroCosto(context, ref),
                  ),
                if (permisos.registrar)
                  IconButton(
                    tooltip: 'Tomar foto',
                    icon: const Icon(Icons.camera_alt),
                    onPressed: procesando
                        ? null
                        : () => _tomarFoto(context, ref),
                  ),
                IconButton(
                  tooltip: 'Ver foto',
                  icon: Icon(
                    Icons.face,
                    color: e.tieneFoto ? AppColors.success : null,
                  ),
                  onPressed: () => _verFoto(context),
                ),
                if (permisos.editarHora)
                  IconButton(
                    tooltip: 'Cambiar hora de entrada',
                    icon: const Icon(Icons.access_time),
                    onPressed: procesando
                        ? null
                        : () => _editarHora(context, ref),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _guion(String value) => value.isEmpty ? '--' : value;
}

/// Columna "Asistencia": doble toque para registrar / rotar el valor del día.
class _ValorDia extends StatelessWidget {
  final String valor;
  final bool procesando;
  final VoidCallback onDoubleTap;

  const _ValorDia({
    required this.valor,
    required this.procesando,
    required this.onDoubleTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: procesando ? null : onDoubleTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Asistencia',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSub,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 40,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.pendingBg,
                  border: Border.all(color: AppColors.pending),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: procesando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        valor.isEmpty ? '--' : valor,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.pending,
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'Doble toque\npara cambiar',
                  style: TextStyle(fontSize: 10, color: AppColors.textSub),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final AsistenciaEmpleado empleado;

  const _Avatar({required this.empleado});

  @override
  Widget build(BuildContext context) {
    final foto = empleado.foto;
    final iniciales = empleado.nombreCompleto
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0])
        .join();

    return CircleAvatar(
      radius: 22,
      backgroundColor: AppColors.pendingBg,
      foregroundImage: foto != null ? MemoryImage(foto) : null,
      child: Text(
        iniciales,
        style: const TextStyle(
          color: AppColors.pending,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Dato({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSub),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 13, color: AppColors.textSub),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _Columna extends StatelessWidget {
  final String label;
  final String value;

  const _Columna(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSub,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, color: AppColors.text),
        ),
      ],
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String text;
  final Color color;
  final Color background;

  const _Etiqueta(this.text, this.color, this.background);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
