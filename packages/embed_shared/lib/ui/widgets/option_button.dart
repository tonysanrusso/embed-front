import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';

/// Una respuesta que se elige tocándola, entre varias de las que solo vale una: «Sí» o
/// «No», el tipo de piel, el fototipo…
class OptionButton extends StatelessWidget {
  const OptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.pill = false,
    super.key,
  });

  final String label;
  final bool selected;

  /// `null` si no se puede cambiar.
  final VoidCallback? onTap;

  /// Una opción de una lista: del ancho de su texto y redondeada del todo.
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.all(Radius.circular(pill ? 26 : 14));
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? AppColors.accent : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.line,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: pill ? 52 : 56,
            padding: EdgeInsets.symmetric(horizontal: pill ? 22 : 8),
            alignment: pill ? null : Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: pill ? 16 : 17,
                      fontWeight: FontWeight.w600,
                      // Lo que no se puede elegir se ve apagado; lo elegido se sigue
                      // leyendo aunque no se pueda cambiar.
                      color: selected
                          ? AppColors.white
                          : onTap == null
                          ? AppColors.onGraphiteMuted
                          : AppColors.ink,
                    ),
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
