import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';

/// Rótulo de un grupo en un menú lateral. Una línea fina lo separa del grupo anterior y el
/// nombre va pequeño, en mayúsculas espaciadas y apagado: se lee como el título del grupo,
/// no como una opción más.
class NavGroupLabel extends StatelessWidget {
  const NavGroupLabel(
    this.label, {
    this.first = false,
    this.onDark = false,
    super.key,
  });

  final String label;

  /// El primer grupo del menú: no hay nada encima que separar.
  final bool first;

  /// Sobre el grafito del menú del panel.
  final bool onDark;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: EdgeInsets.only(top: first ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!first) ...[
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: onDark ? AppColors.graphiteRaised : AppColors.mist,
            ),
            const SizedBox(height: 20),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
                color: onDark ? AppColors.onGraphiteFaint : AppColors.inkMuted,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
