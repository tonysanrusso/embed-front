import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';

/// Una respuesta que se elige tocándola, de las que piden una frase que explique lo que
/// implica: qué ha pasado con una cita que no se va a hacer, o cada cuánto se firma un
/// consentimiento.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    required this.title,
    required this.detail,
    required this.selected,
    required this.onTap,
    this.warns = false,
    super.key,
  });

  final String title;

  /// Lo que implica elegirla.
  final String detail;

  /// Lo que implica es algo en contra de la clienta: se escribe en rojo.
  final bool warns;
  final bool selected;

  /// `null` si no se puede cambiar.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(
            color: selected ? AppColors.ink : AppColors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? AppColors.ink : AppColors.inkMuted,
                      width: 1.5,
                    ),
                  ),
                  child: selected
                      ? const DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox.square(dimension: 10),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: text.titleMedium?.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        detail,
                        style: text.bodyMedium?.copyWith(
                          color: warns ? AppColors.danger : AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
