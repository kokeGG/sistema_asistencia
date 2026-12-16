import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Escala tipográfica centralizada del Design System AddControl v2.
/// Usar siempre estos estilos en lugar de TextStyle() sueltos con tamaños arbitrarios.
///
/// IMPORTANTE: `DropdownButtonFormField` / `DropdownButton` SIEMPRE requieren
/// un `style:` explícito (ej. `AppTextStyles.body`). Si se omite, Flutter usa
/// `Theme.textTheme.titleMedium` como fallback, que en este proyecto está
/// definido en 30px bold (ver `app_theme.dart`) — esto provoca que el hint
/// y el texto seleccionado del dropdown se vean enormes.
class AppTextStyles {
  AppTextStyles._();

  // Título de AppBar
  static const TextStyle screenTitle = TextStyle(
      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17);

  // Subtítulo de AppBar
  static const TextStyle screenSubtitle = TextStyle(
      color: Colors.white70, fontSize: 12, fontWeight: FontWeight.normal);

  // Encabezado de sección dentro de tarjeta (_SectionHeader)
  static const TextStyle sectionHeader = TextStyle(
      color: AppColors.principal, fontWeight: FontWeight.bold, fontSize: 12);

  // Título dentro de tarjeta de detalle / modal
  static const TextStyle cardTitle = TextStyle(
      color: AppColors.text, fontWeight: FontWeight.bold, fontSize: 14);

  // Label de campo de formulario
  static const TextStyle label = TextStyle(
      fontSize: 12, color: AppColors.textSub, fontWeight: FontWeight.w600);

  // Texto de entrada de campos / dropdowns (usar SIEMPRE en DropdownButtonFormField)
  static const TextStyle body = TextStyle(fontSize: 13, color: AppColors.text);

  // Hint / placeholder de campos y dropdowns
  static const TextStyle hint = TextStyle(color: Colors.grey, fontSize: 13);

  // Valor secundario (filas de info, celdas de tabla)
  static const TextStyle value = TextStyle(fontSize: 13.5, color: AppColors.text);

  // Caption / texto pequeño (chips, botones de acción rápida, status chip)
  static const TextStyle caption = TextStyle(
      fontSize: 11, color: AppColors.textSub, fontWeight: FontWeight.w600);

  // Encabezado de columna en tablas
  static const TextStyle tableHeader = TextStyle(
      color: AppColors.principal, fontSize: 12, fontWeight: FontWeight.bold);
}
