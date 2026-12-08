import 'package:material_ui/material_ui.dart';

/// La opción de añadir algo a lo que se está viendo: un producto a la venta, otro
/// servicio a la cita, una fase… Lleva siempre el «+», para que se lea como algo que se
/// puede tocar y no como un texto más.
class AddButton extends StatelessWidget {
  const AddButton({required this.label, required this.onPressed, super.key});

  final String label;

  /// `null` mientras no se puede añadir.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.add),
    label: Text(label),
  );
}
