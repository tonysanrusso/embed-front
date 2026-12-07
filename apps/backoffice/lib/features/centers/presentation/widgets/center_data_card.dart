import 'package:embed_shared/ui/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/load_error_row.dart';
import '../../../../core/ui/widgets/panel_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/centers_ports.dart';
import '../../domain/model/center_detail.dart';

/// Lo que el panel lleva del centro: cómo se llama, a quién se llama y las notas.
class CenterDataCard extends StatelessWidget {
  const CenterDataCard({required this.center, required this.onEdit, super.key});

  final CenterDetail center;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    FactRow row(String label, String? value) => FactRow(
      label: label,
      value: value ?? l10n.centerNotNoted,
      valueColor: value == null ? AppColors.inkMuted : null,
    );

    return PanelCard(
      title: l10n.centerDataTitle,
      action: TextButton(onPressed: onEdit, child: Text(l10n.centerEdit)),
      children: [
        row(l10n.centerTradeName, center.tradeName),
        row(l10n.centersColumnOwner, center.ownerName),
        row(l10n.centerContactEmail, center.ownerEmail),
        row(l10n.centerPhone, center.ownerPhone),
        row(l10n.centerNotesLabel, center.notes),
      ],
    );
  }
}

/// Lo que el centro ha puesto de sí mismo en sus ajustes. Aquí solo se lee.
class CenterBusinessCard extends ConsumerWidget {
  const CenterBusinessCard({required this.center, super.key});

  final CenterDetail center;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final names = ref.watch(centerTypeNamesProvider);

    FactRow row(String label, String? value) => FactRow(
      label: label,
      value: value ?? l10n.centerNotSet,
      valueColor: value == null ? AppColors.inkMuted : null,
    );

    // Mientras no se sabe cómo se llaman sus tipos, sus códigos no dicen nada.
    final loaded = names.value;
    final types = center.centerTypes.isEmpty
        ? null
        : loaded == null && !names.hasError
        ? '…'
        : [for (final code in center.centerTypes) loaded?[code] ?? code]
              .join(' · ');

    return PanelCard(
      title: l10n.centerBusinessTitle,
      children: [
        row(l10n.centerLegalName, center.legalName),
        row(l10n.centerTaxId, center.taxId),
        row(l10n.centerTypes, types),
        // Sin sus nombres salen los códigos: se dice, y se puede volver a pedir.
        if (loaded == null && names.hasError && center.centerTypes.isNotEmpty)
          LoadErrorRow(
            text: l10n.centerTypesError,
            onRetry: () => ref.invalidate(centerTypeNamesProvider),
          ),
        row(l10n.centerBilling, switch (center.billingMode) {
          BillingMode.external => l10n.centerBillingExternal,
          BillingMode.managed => l10n.centerBillingManaged,
          BillingMode.ownProvider => l10n.centerBillingOwnProvider,
        }),
      ],
    );
  }
}
