import 'package:material_ui/material_ui.dart';

/// Da a su contenido todo el alto que hay. Si no llega a [minHeight] —lo normal: el teclado
/// está en pantalla—, el contenido conserva ese alto y se desliza, en vez de aplastarse:
/// lo que se está escribiendo queda a la vista y nada se sale de su sitio.
///
/// El contenido está siempre en el mismo sitio del árbol, quepa o no: si al salir el
/// teclado cambiara de sitio, Flutter lo crearía de nuevo y se perdería lo que tuviera
/// escrito o elegido, y el campo que se acaba de tocar perdería el foco.
class FitOrScroll extends StatelessWidget {
  const FitOrScroll({required this.minHeight, required this.child, super.key});

  /// El alto para el que el contenido está compuesto.
  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fits = constraints.maxHeight >= minHeight;
        return SingleChildScrollView(
          // Si cabe no hay nada que deslizar: el gesto es de lo que haya dentro.
          physics: fits ? const NeverScrollableScrollPhysics() : null,
          child: SizedBox(
            height: fits ? constraints.maxHeight : minHeight,
            child: child,
          ),
        );
      },
    );
  }
}
