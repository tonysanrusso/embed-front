import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';

/// Una hora libre a la que cabe la cita. La elegida se pinta con el acento.
class SlotChip extends StatelessWidget {
  const SlotChip({
    required this.minute,
    required this.selected,
    required this.onTap,
    this.label,
    super.key,
  });

  /// Inicio de la cita, en minutos desde la medianoche de la sede.
  final int minute;

  /// Lo que dice en vez de la hora sola: «Ahora · 10:07».
  final String? label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final time = label ?? clockText(minute);
    return Semantics(
      button: true,
      selected: selected,
      label: time,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.accent : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.line,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 92,
            height: 52,
            child: Center(
              child: Text(
                time,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.white : AppColors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
