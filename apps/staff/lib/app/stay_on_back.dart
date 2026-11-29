import 'package:material_ui/material_ui.dart';

/// El botón «atrás» de Android no saca de la app. La app no tiene rutas: sin esto, «atrás»
/// la cerraría desde cualquier pantalla, y en una tablet de mostrador eso es perder lo que
/// se estaba haciendo. De cada pantalla se sale con su propia flecha. El teclado en
/// pantalla lo sigue cerrando el sistema, antes de llegar aquí.
class StayOnBack extends StatelessWidget {
  const StayOnBack({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(canPop: false, child: child);
}
