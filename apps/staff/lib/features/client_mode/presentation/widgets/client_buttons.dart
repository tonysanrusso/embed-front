import 'package:material_ui/material_ui.dart';

/// Los botones del modo clienta, más grandes que los del personal: quien los toca no
/// conoce la app y a veces lo hace con el lápiz.
///
/// El tamaño de la letra va en el texto de cada botón y no en su estilo: así conserva la
/// tipografía y el peso que el tema da a todos los botones.
abstract final class ClientButtons {
  /// La letra de lo que hace avanzar.
  static const label = TextStyle(fontSize: 20);

  /// La letra de la otra salida de un paso.
  static const secondaryLabel = TextStyle(fontSize: 18);

  /// La letra de lo que no es para la clienta: devolver la tablet.
  static const quietLabel = TextStyle(fontSize: 14);

  /// Lo que hace avanzar: continuar, confirmar, firmar.
  static final primary = FilledButton.styleFrom(minimumSize: const Size(0, 76));

  /// La otra salida de una pantalla.
  static final secondary = OutlinedButton.styleFrom(
    minimumSize: const Size(0, 64),
  );
}
