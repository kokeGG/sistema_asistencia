import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/helpers/helpers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/widgets.dart';
import '../../domain/domain.dart';
import '../providers/empresas_provider.dart';

/// Selección de la empresa con la que se va a trabajar, después del login.
class EmpresaScreen extends StatelessWidget {
  const EmpresaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthCardScaffold(child: _EmpresaForm());
  }
}

class _EmpresaForm extends ConsumerStatefulWidget {
  const _EmpresaForm();

  @override
  ConsumerState<_EmpresaForm> createState() => _EmpresaFormState();
}

class _EmpresaFormState extends ConsumerState<_EmpresaForm> {
  int? _idSeleccionado;
  bool _isFormPosted = false;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    // Si viene de "Cambiar empresa", preselecciona la actual.
    _idSeleccionado = ref.read(authProvider).empresa?.id;
  }

  Future<void> _onEntrar(List<Empresa> empresas) async {
    setState(() => _isFormPosted = true);
    final empresa = empresas.where((e) => e.id == _idSeleccionado).firstOrNull;
    if (empresa == null) return;

    setState(() => _isPosting = true);
    await ref.read(authProvider.notifier).seleccionarEmpresa(empresa);
    if (mounted) context.go('/asistencia');
  }

  @override
  Widget build(BuildContext context) {
    final empresasAsync = ref.watch(empresasProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Inicia Sesión',
          style: TextStyle(
            color: AppColors.text,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 28),

        empresasAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (error, _) => _ErrorEmpresas(
            message: error.toString(),
            onRetry: () => ref.invalidate(empresasProvider),
          ),
          data: (empresas) => Column(
            children: [
              _EmpresaDropdown(
                empresas: empresas,
                idSeleccionado: _idSeleccionado,
                errorText: _isFormPosted && _idSeleccionado == null
                    ? 'Elige una empresa'
                    : null,
                onChanged: (id) => setState(() => _idSeleccionado = id),
              ),
              const SizedBox(height: 40),
              EntrarButton(
                isLoading: _isPosting,
                onPressed: empresas.isEmpty ? null : () => _onEntrar(empresas),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        TextButton(
          onPressed: () => ref.read(authProvider.notifier).logout(),
          child: const Text(
            'Cerrar sesión',
            style: TextStyle(color: AppColors.textSub, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _EmpresaDropdown extends StatelessWidget {
  final List<Empresa> empresas;
  final int? idSeleccionado;
  final String? errorText;
  final ValueChanged<int?> onChanged;

  const _EmpresaDropdown({
    required this.empresas,
    required this.idSeleccionado,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    if (empresas.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'No tienes empresas asignadas',
          style: TextStyle(color: AppColors.textSub, fontSize: 14),
        ),
      );
    }

    // Si la empresa guardada ya no viene en el listado, no se preselecciona.
    final existe = empresas.any((e) => e.id == idSeleccionado);

    return DropdownButtonFormField<int>(
      initialValue: existe ? idSeleccionado : null,
      isExpanded: true,
      // Ver nota en AppTextStyles: el dropdown siempre necesita style explícito.
      style: const TextStyle(fontSize: 15, color: AppColors.text),
      dropdownColor: Colors.white,
      menuMaxHeight: 400,
      hint: const Text(
        'Elige una empresa',
        style: TextStyle(fontSize: 15, color: AppColors.text),
      ),
      decoration: InputDecoration(
        labelText: 'Empresa',
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        floatingLabelStyle: const TextStyle(color: Colors.grey),
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.success, width: 2),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.error, width: 2),
        ),
      ),
      items: empresas
          .map((e) => DropdownMenuItem<int>(
                value: e.id,
                child: Text(
                  e.razonSocial,
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _ErrorEmpresas extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorEmpresas({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.error, fontSize: 14),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Reintentar'),
        ),
      ],
    );
  }
}
