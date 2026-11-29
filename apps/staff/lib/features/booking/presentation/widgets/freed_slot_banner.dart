import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

/// El aviso de que se ha liberado un hueco en el que encaja alguien de la lista de espera.
/// Se queda a la vista hasta que se mira quién o se cierra: quien cancela una cita suele
/// tener algo más entre manos.
class FreedSlotBanner extends StatelessWidget {
  const FreedSlotBanner({
    required this.when,
    required this.fitting,
    required this.onSee,
    required this.onDismiss,
    super.key,
  });

  /// Cuándo es el hueco: «lun, 23 nov a las 10:00».
  final String when;

  /// Cuántas de la lista de espera encajan en él.
  final int fitting;

  /// Abre la lista con solo las que encajan.
  final VoidCallback onSee;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.accentSoft,
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.waitlistFreed(fitting, when),
                style: text.bodyMedium?.copyWith(color: AppColors.ink),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: onSee,
              child: Text(l10n.waitlistSeeFitting),
            ),
            IconButton(
              tooltip: l10n.waitlistDismissFreed,
              onPressed: onDismiss,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
