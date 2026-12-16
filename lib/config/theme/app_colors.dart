import 'package:flutter/material.dart';

/// Paleta de colores centralizada del Design System AddControl v2.
/// Usar siempre estas constantes en lugar de literales Color() en el código UI.
class AppColors {
  AppColors._();

  // ── Colores principales ──────────────────────────────────────────────────
  static const Color principal = Color(0xFF1ABFF5); // color principal de la app
  static const Color secundario = Color(0xFF2C87E4); // color secundario, 2do color del gradiente de AppBar/cards
  static const Color colorLight  = Color(0xFFE8EBF3);
  static const Color purpleLight = Color(0xFFEDE9FE); // fondos suaves / badges / avatares circulares
  static const Color purpleBorder = Color(0xFFDDD6FE); // borde de chips/botones tintados en purpleLight

  // ── Login (mismos colores que la pantalla web) ───────────────────────────
  static const Color loginGradientStart  = Color(0xFF020024);
  static const Color loginGradientMiddle = Color(0xFF090979);
  static const Color loginGradientEnd    = Color(0xFF00D4FF);
  static const Color loginButton         = Color(0xFFEF6C00);

  // ── Barra superior (igual que la web de asistencias) ─────────────────────
  static const Color appBar = Color(0xFF0288D1);

  // ── Indicadores ──────────────────────────────────────────────────────────
  static const Color notificationDot = Color(0xFFFBBF24); // punto de "filtros activos"

  // ── Fondo y superficie ───────────────────────────────────────────────────
  static const Color bg      = Color(0xFFF8F7FF);
  static const Color surface = Color(0xFFF3F4F6);

  // ── Tipografía ───────────────────────────────────────────────────────────
  static const Color text    = Color(0xFF1A1A2E);
  static const Color textSub = Color(0xFF6B7280);

  // ── Bordes ───────────────────────────────────────────────────────────────
  static const Color border = Color(0xFFE5E7EB);

  // ── Semánticos ───────────────────────────────────────────────────────────
  static const Color success   = Color(0xFF059669);
  static const Color successBg = Color(0xFFD1FAE5);

  static const Color error   = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEE2E2);

  // Advertencia: usado para marcas que requieren atención sin ser un error
  // (ej. requisición con aditiva pendiente por autorizar, insumo excedido).
  static const Color warning   = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF3C7);

  static const Color cancelled   = Color(0xFF6B7280);
  static const Color cancelledBg = Color(0xFFF3F4F6);

  static const Color pending   = Color(0xFF2563EB);
  static const Color pendingBg = Color(0xFFDBEAFE);

  // ── Estatus de Tickets (Mesa de ayuda) ───────────────────────────────────
  // Paleta propia del módulo: son 6 estados de flujo, no los 4 semánticos de
  // arriba. Se consumen vía `getStatusColor`/`getStatusBackgroundColor` de
  // `ticket_status_rules.dart` — no usar los literales directo en la UI.
  static const Color ticketPendiente     = Color(0xFFCA8925);
  static const Color ticketPendienteBg   = Color(0xFFFAF1E8);
  static const Color ticketEnProceso     = Color(0xFF624DC7);
  static const Color ticketEnProcesoBg   = Color(0xFFF1EDFB);
  static const Color ticketSolicitado    = Color(0xFF5562CC);
  static const Color ticketSolicitadoBg  = Color(0xFFEEF0FA);
  static const Color ticketResuelto      = Color(0xFF30895D);
  static const Color ticketResueltoBg    = Color(0xFFEBF6F1);
  static const Color ticketCancelado     = Color(0xFFC94C5C);
  static const Color ticketCanceladoBg   = Color(0xFFFAEBEE);

  // ── Prioridades de Tickets ───────────────────────────────────────────────
  // Reutilizan la paleta de estatus para no fragmentar el módulo:
  // Alta = rojo de cancelado, Media = ámbar de pendiente, Baja = verde de resuelto.
  static const Color prioridadAlta    = ticketCancelado;
  static const Color prioridadAltaBg  = ticketCanceladoBg;
  static const Color prioridadMedia   = ticketPendiente;
  static const Color prioridadMediaBg = ticketPendienteBg;
  static const Color prioridadBaja    = ticketResuelto;
  static const Color prioridadBajaBg  = ticketResueltoBg;

  // Distintivo de ticket con cambios sin ver (marco del card en el listado).
  static const Color ticketHasCambio = Color(0xFFFFA500);

  // Paleta rotativa de los KPIs por tipo (índice = IdTipo % 6) y barra "Total".
  // Mismos valores que `TICKET_COLORES.TIPO` de la web.
  static const List<Color> ticketTipoPalette = [
    Color(0xFF0F8BFD),
    Color(0xFF624DC7),
    Color(0xFFCA8925),
    Color(0xFF30895D),
    Color(0xFFC94C5C),
    Color(0xFF5562CC),
  ];
  static const Color ticketKpiTotal = Color(0xFF0F8BFD);

  // ── Tipos de movimiento de Recursos de obra ──────────────────────────────
  // Taxonomía de 10 tipos (no son un estatus). Se consumen vía
  // `recurso_obra_movimiento_rules.dart` — no usar los literales directo en la UI.
  static const Color movEntrada = Color(0xFF16A34A);
  static const Color movEntradaBg = Color(0xFFDCFCE7);
  static const Color movAsignacion = Color(0xFF2563EB);
  static const Color movAsignacionBg = Color(0xFFDBEAFE);
  static const Color movPrestamo = Color(0xFF7C3AED);
  static const Color movPrestamoBg = Color(0xFFEDE9FE);
  static const Color movDevolucion = Color(0xFF0891B2);
  static const Color movDevolucionBg = Color(0xFFCFFAFE);
  static const Color movTraspaso = Color(0xFFD97706);
  static const Color movTraspasoBg = Color(0xFFFEF3C7);
  static const Color movEnvioMantenimiento = Color(0xFFEA580C);
  static const Color movEnvioMantenimientoBg = Color(0xFFFFEDD5);
  static const Color movRetornoMantenimiento = Color(0xFF0D9488);
  static const Color movRetornoMantenimientoBg = Color(0xFFCCFBF1);
  static const Color movBaja = Color(0xFFDC2626);
  static const Color movBajaBg = Color(0xFFFEE2E2);
  static const Color movConsumo = Color(0xFF64748B);
  static const Color movConsumoBg = Color(0xFFF1F5F9);
  static const Color movAjuste = Color(0xFF9333EA);
  static const Color movAjusteBg = Color(0xFFF3E8FF);
}
