import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Una etiqueta de las que el centro pone a sus clientas («VIP», «Sensible al dolor»), tal
/// como se pinta: su nombre y su color, opaco, como `0xFFRRGGBB`; `null` si no tiene.
typedef TagLabel = ({String name, int? color});

/// El punto de color de una etiqueta. Sin color, un punto apagado que guarda su sitio.
class TagDot extends StatelessWidget {
  const TagDot({required this.color, this.size = 12, super.key});

  final int? color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: switch (color) {
        null => AppColors.line,
        final color => Color(color),
      },
    ),
  );
}

/// Las etiquetas de una clienta, a la vista donde se la atiende o se le da cita. Sin
/// etiquetas no ocupa sitio.
class TagChips extends StatelessWidget {
  const TagChips({required this.tags, this.onWhite = true, super.key});

  final List<TagLabel> tags;

  /// Van sobre blanco. Sobre el gris de fondo se pintan en blanco, para que se vean.
  final bool onWhite;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in tags)
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: onWhite ? AppColors.stone : AppColors.white,
              borderRadius: const BorderRadius.all(Radius.circular(15)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tag.color != null) ...[
                  TagDot(color: tag.color, size: 9),
                  const SizedBox(width: 7),
                ],
                Text(
                  tag.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
