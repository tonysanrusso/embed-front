import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';

/// Qué significa un estado. El color de una etiqueta sale de aquí, nunca de la pantalla
/// donde se pinta: el mismo estado se ve igual en toda la app.
enum StatusTone {
  /// En espera: todo en orden y no toca hacer nada todavía («Reservada», «Sin avisar»).
  neutral,

  /// Asegurado o avisado («Confirmada», «Aviso enviado», «Adelanto pagado»).
  info,

  /// Aquí y ahora: la clienta está en el centro, o es lo tuyo («Llegó», «Puede pasar»).
  highlight,

  /// Está pasando en este momento («En curso», «Abierta»). La única etiqueta rellena.
  active,

  /// Hecho y en orden, sin nada pendiente («Finalizada», «Pagada», «Cuadró»).
  positive,

  /// Pide algo para seguir, sin cortar el paso («Por cobrar», «Falta el adelanto»).
  attention,

  /// Algo salió mal o corta el paso («No se presentó», «Anulada», «Faltó»).
  critical,

  /// Ya no cuenta: terminó sin efecto o no está en uso («Cancelada», «Retirado»). Sin
  /// relleno, para que pese menos que todo lo demás.
  inactive;

  /// Color del texto y del punto de la etiqueta.
  Color get foreground => switch (this) {
    neutral => AppColors.inkSoft,
    info => AppColors.info,
    highlight => AppColors.accent,
    active => AppColors.white,
    positive => AppColors.success,
    attention => AppColors.warning,
    critical => AppColors.danger,
    inactive => AppColors.inkMuted,
  };

  /// Fondo de la etiqueta.
  Color get background => switch (this) {
    neutral => AppColors.neutralSoft,
    info => AppColors.infoSoft,
    highlight => AppColors.accentTint,
    active => AppColors.accent,
    positive => AppColors.successSoft,
    attention => AppColors.warningSoft,
    critical => AppColors.dangerSoft,
    inactive => AppColors.white,
  };

  /// Borde de la etiqueta: solo la que ya no cuenta lo lleva distinto de su fondo.
  Color get border => this == inactive ? AppColors.line : background;

  /// Color del punto: el del texto, salvo en la que ya no cuenta, que va más apagado.
  Color get dot => this == inactive ? AppColors.line : foreground;

  /// Fondo de una tarjeta entera en este estado (las citas de la agenda).
  Color get card => switch (this) {
    neutral => AppColors.white,
    info => const Color(0xFFF1F5F9),
    highlight => AppColors.accentTint,
    active => const Color(0xFFE4D6CB),
    positive => const Color(0xFFEEF5F0),
    attention => AppColors.warningSoft,
    critical => AppColors.dangerSoft,
    inactive => AppColors.stone,
  };

  /// Borde de esa tarjeta.
  Color get cardBorder => switch (this) {
    neutral => AppColors.line,
    info => const Color(0xFFD5E0EA),
    highlight => const Color(0xFFE0D0C3),
    active => const Color(0xFFCDB8A8),
    positive => const Color(0xFFD3E5DA),
    attention => const Color(0xFFE9D8B8),
    critical => const Color(0xFFEBCFC8),
    inactive => AppColors.mist,
  };
}

/// La etiqueta de estado de toda la app: una píldora con un punto del color de lo que
/// significa. Dice en qué está algo; lo que se puede hacer va en un botón aparte.
class StatusTag extends StatelessWidget {
  const StatusTag(
    this.label, {
    required this.tone,
    this.small = false,
    this.onCard = false,
    super.key,
  });

  final String label;
  final StatusTone tone;

  /// La pequeña, para dentro de una tarjeta de la agenda.
  final bool small;

  /// Va sobre una tarjeta de su mismo tono: se aclara su fondo para que se distinga.
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final tinted = onCard && tone != StatusTone.active;
    final background = tinted ? AppColors.white : tone.background;
    final border = tinted ? AppColors.white : tone.border;
    final dot = small ? 5.0 : 6.0;
    return Container(
      height: small ? 20 : 24,
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: border),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: dot,
            height: dot,
            decoration: BoxDecoration(color: tone.dot, shape: BoxShape.circle),
          ),
          SizedBox(width: small ? 5 : 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: small ? 11 : 13,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: tone.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
