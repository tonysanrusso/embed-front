import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

/// Los colores que se ofrecen para una etiqueta: pocos y sobrios, para que se distingan
/// de un vistazo sin llenar la ficha de color.
const tagPalette = [
  0xFFC9A227,
  0xFF8F2F23,
  0xFF55514C,
  0xFF25584D,
  0xFF3F5E78,
  0xFF6E4A6B,
];

/// Elige el color de una etiqueta, o que no tenga ninguno.
class TagColorPicker extends StatelessWidget {
  const TagColorPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final int? selected;

  /// `null` si no se puede cambiar.
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = this.selected;
    final onChanged = this.onChanged;
    // Un color puesto fuera de la app se sigue pudiendo dejar como está.
    final colors = [
      if (selected != null && !tagPalette.contains(selected)) selected,
      ...tagPalette,
    ];

    Widget swatch(int? color, String label) {
      final chosen = color == selected;
      return Semantics(
        button: true,
        selected: chosen,
        label: label,
        child: InkResponse(
          key: ValueKey<int?>(color),
          onTap: onChanged == null ? null : () => onChanged(color),
          radius: 24,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            child: Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: chosen ? AppColors.ink : const Color(0x00000000),
                  width: 2,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color == null ? AppColors.white : Color(color),
                  border: color == null
                      ? Border.all(color: AppColors.line, width: 1.5)
                      : null,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        swatch(null, l10n.tagNoColor),
        for (final (index, color) in colors.indexed)
          swatch(color, l10n.tagColorOption(index + 1)),
      ],
    );
  }
}
