import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Las pantallas se diseñan para la tablet en horizontal. Si la pantalla está en vertical
/// se pide girarla en lugar de mostrar las pantallas cortadas.
///
/// Hace falta además de `screenOrientation` en el manifiesto: desde Android 16 el sistema
/// ignora esa restricción en pantallas grandes (ancho mínimo de 600 dp o más) para las apps
/// que apuntan a la API 36 o superior.
class LandscapeOnly extends StatelessWidget {
  const LandscapeOnly({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width >= size.height) {
      return child;
    }
    return ColoredBox(
      color: AppColors.graphite,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Text(
            AppLocalizations.of(context).rotateDevice,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: AppColors.stone),
          ),
        ),
      ),
    );
  }
}
