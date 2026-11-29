import 'package:embed_shared/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Un panel a un lado, sobre lo que hay debajo, que sigue a la vista: para dar de alta o
/// para editar.
class SidePanel extends StatelessWidget {
  const SidePanel({required this.onDismiss, required this.children, super.key});

  /// Tocar fuera lo cierra; `null` mientras no se puede cerrar.
  final VoidCallback? onDismiss;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onDismiss,
            child: const ColoredBox(color: Color(0x33000000)),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Material(
            color: AppColors.white,
            child: SizedBox(
              width: 520,
              height: double.infinity,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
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

/// Un campo de texto de un formulario del panel, con su aire debajo.
class PanelTextField extends StatelessWidget {
  const PanelTextField({
    required this.controller,
    required this.label,
    required this.onChanged,
    this.keyboard,
    this.maxLength = 150,
    this.lines = 1,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboard;
  final int maxLength;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: keyboard,
        maxLength: maxLength,
        minLines: lines,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          counterText: '',
          // En un campo de varias líneas, el rótulo va arriba, donde se empieza a escribir.
          alignLabelWithHint: lines > 1,
        ),
      ),
    );
  }
}
