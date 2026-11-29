import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Círculo con las iniciales de una persona.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    required this.name,
    required this.size,
    this.color,
    super.key,
  });

  final String name;
  final double size;

  /// Color propio de la persona en la agenda; sin él, un gris neutro.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final background = color ?? AppColors.mist;
    final onDark =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: background),
        child: Text(
          _initials(name),
          style: TextStyle(
            fontSize: size * 0.32,
            fontWeight: FontWeight.w600,
            color: onDark ? AppColors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }

  /// Las iniciales de las dos primeras palabras del nombre.
  static String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word.characters.first.toUpperCase())
      .join();
}
