import 'package:material_ui/material_ui.dart';

/// Un campo de texto de un formulario del panel, con su aire debajo.
class PanelTextField extends StatelessWidget {
  const PanelTextField({
    required this.controller,
    required this.label,
    this.onChanged,
    this.keyboard,
    this.maxLength = 150,
    this.lines = 1,
    super.key,
  });

  final TextEditingController controller;
  final String label;

  /// Sin él cuando quien lo usa ya escucha al controlador.
  final ValueChanged<String>? onChanged;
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
