import 'package:embed_shared/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Unas pocas opciones de las que vale una, juntas en una sola pieza: «Día · Semana».
/// Más ligera que una fila de botones, para cuando elegir no es lo principal de la
/// pantalla.
class Segments<T> extends StatelessWidget {
  const Segments({
    required this.selected,
    required this.labels,
    required this.onSelected,
    super.key,
  });

  final T selected;

  /// Las opciones, en su orden, con cómo se llama cada una.
  final Map<T, String> labels;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(10));
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: AppColors.stone,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final MapEntry(key: option, value: label) in labels.entries)
            Semantics(
              button: true,
              inMutuallyExclusiveGroup: true,
              checked: option == selected,
              child: Material(
                color: option == selected ? AppColors.white : AppColors.stone,
                borderRadius: radius,
                elevation: option == selected ? 1 : 0,
                shadowColor: AppColors.line,
                child: InkWell(
                  onTap: () => onSelected(option),
                  borderRadius: radius,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: option == selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: option == selected
                            ? AppColors.ink
                            : AppColors.inkSoft,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
