import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';

/// Fondo con el degradado horizontal de la pantalla de login web
/// (azul marino → índigo → cian).
class LoginBackground extends StatelessWidget {
  final Widget child;

  const LoginBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.loginGradientStart,
            AppColors.loginGradientMiddle,
            AppColors.loginGradientEnd,
          ],
          stops: [0.0, 0.35, 1.0],
        ),
      ),
      child: child,
    );
  }
}
