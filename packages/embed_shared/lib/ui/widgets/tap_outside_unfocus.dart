import 'package:flutter/widgets.dart';

/// Al tocar fuera de un campo de texto, el campo suelta el foco y el teclado se va. En una
/// tablet, por defecto, el teclado se queda hasta que se cierra con su propia flecha.
///
/// Va una sola vez, por encima de todas las pantallas: vale para todos los campos de la
/// app sin que ninguno tenga que decir nada. Tocar otro campo no cuenta como «fuera» (el
/// teclado no parpadea al pasar de uno a otro), y lo que se toca —un botón, una fila—
/// hace lo suyo igual.
class TapOutsideUnfocus extends StatelessWidget {
  const TapOutsideUnfocus({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Actions(
      actions: {
        EditableTextTapOutsideIntent:
            CallbackAction<EditableTextTapOutsideIntent>(
              onInvoke: (intent) {
                intent.focusNode.unfocus();
                return null;
              },
            ),
      },
      child: child,
    );
  }
}
