import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';

/// Botón naranja "ENTRAR" con ícono de enviar, como en la versión web.
class EntrarButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const EntrarButton({super.key, this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.loginButton,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.loginButton.withValues(alpha: 0.7),
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.2),
              )
            : const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'ENTRAR',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(width: 14),
                  Icon(Icons.send, size: 20),
                ],
              ),
      ),
    );
  }
}
