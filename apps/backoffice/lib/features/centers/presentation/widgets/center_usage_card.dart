import 'package:embed_shared/ui/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/panel_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/centers_ports.dart';
import '../../domain/model/center_detail.dart';
import 'money_text.dart';

/// Cuánto usa el centro la plataforma: su equipo y sus tablets, y lo que lleva de mes.
class CenterUsageCard extends ConsumerWidget {
  const CenterUsageCard({required this.center, super.key});

  final CenterDetail center;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final usage = ref.watch(centerUsageProvider(center.id));
    final loaded = usage.value;

    Widget figure(int count, String label) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$count', style: text.headlineMedium),
          Text(label, style: text.bodySmall),
        ],
      ),
    );

    return PanelCard(
      title: loaded == null
          ? l10n.centerUsage
          : l10n.centerUsageOf(
              DateFormat.MMMM(locale).format(loaded.monthStart).toUpperCase(),
            ),
      children: [
        if (loaded != null) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              figure(loaded.staff, l10n.centerUsageStaff(loaded.staff)),
              const SizedBox(width: 16),
              figure(loaded.devices, l10n.centerUsageDevices(loaded.devices)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              figure(
                loaded.appointments,
                l10n.centerUsageAppointments(loaded.appointments),
              ),
              const SizedBox(width: 16),
              figure(
                loaded.sales,
                l10n.centerUsageSales(
                  loaded.sales,
                  moneyText(
                    loaded.salesAmount,
                    currency: loaded.currency,
                    locale: center.locale,
                  ),
                ),
              ),
            ],
          ),
        ] else if (usage.hasError)
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.centerUsageError,
                  style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ),
              TextButton(
                onPressed: () => ref.invalidate(centerUsageProvider(center.id)),
                child: Text(l10n.retry),
              ),
            ],
          )
        else
          const Padding(
            padding: EdgeInsets.all(10),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
