import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';

/// Un panel a un lado, sobre lo que hay debajo, que sigue a la vista: para dar de alta,
/// para editar o para decidir algo sin salir de la pantalla.
class SidePanel extends StatelessWidget {
  const SidePanel({required this.onDismiss, required this.children, super.key})
    : _width = 520,
      _padding = const EdgeInsets.fromLTRB(32, 28, 32, 24);

  /// Más estrecho, para lo que se decide en un par de toques.
  const SidePanel.narrow({
    required this.onDismiss,
    required this.children,
    super.key,
  }) : _width = 440,
       _padding = const EdgeInsets.fromLTRB(28, 28, 28, 24);

  /// Tocar fuera lo cierra; `null` mientras no se puede cerrar.
  final VoidCallback? onDismiss;
  final List<Widget> children;
  final double _width;
  final EdgeInsets _padding;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onDismiss,
            child: const ColoredBox(color: AppColors.scrim),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Material(
            color: AppColors.white,
            child: SizedBox(
              width: _width,
              height: double.infinity,
              child: SingleChildScrollView(
                padding: _padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
