import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Los otros tonos de una opción secundaria (el `TextButton` del tema, que es del color
/// de acento): la misma forma, con el color de lo que hace o de dónde está.
abstract final class OptionTone {
  /// Lo que quita o deshace algo que no vuelve: retirar del catálogo, anular una venta…
  static final ButtonStyle danger = TextButton.styleFrom(
    foregroundColor: AppColors.danger,
    backgroundColor: AppColors.dangerSoft,
  );

  /// Sobre un fondo oscuro, donde el tono claro del tema deslumbraría.
  static final ButtonStyle onDark = TextButton.styleFrom(
    foregroundColor: AppColors.white,
    backgroundColor: AppColors.graphiteRaised,
  );
}
