import 'package:embed_shared/ui/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/centers_ports.dart';
import 'widgets/center_access_card.dart';
import 'widgets/center_data_card.dart';
import 'widgets/center_modules_card.dart';
import 'widgets/center_state_card.dart';
import 'widgets/center_status_tag.dart';
import 'widgets/center_usage_card.dart';
import 'widgets/edit_center_panel.dart';

/// Un centro por dentro. A la izquierda lo que se cambia —su estado, sus fechas y sus
/// datos— y lo que él ha puesto de sí; a la derecha lo que se consulta: cuánto usa la
/// plataforma, qué módulos tiene y quién entra a administrarlo.
class CenterDetailView extends ConsumerStatefulWidget {
  const CenterDetailView({
    required this.centerId,
    required this.superadmin,
    required this.onBack,
    super.key,
  });

  final String centerId;

  /// Quien mira es superadmin: cambia el estado, los módulos y el acceso. Soporte, no.
  final bool superadmin;

  /// Vuelve a la lista.
  final VoidCallback onBack;

  @override
  ConsumerState<CenterDetailView> createState() => _CenterDetailViewState();
}

class _CenterDetailViewState extends ConsumerState<CenterDetailView> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final detail = ref.watch(centerDetailProvider(widget.centerId));
    // Mientras se vuelve a pedir tras un cambio, sigue a la vista el que había.
    final center = detail.value;
    final countries = ref.watch(countriesProvider).value ?? const [];
    const gap = SizedBox(height: 14);

    return Stack(
      // Ocupa todo su hueco aunque el contenido sea corto: la edición se abre sobre él.
      fit: StackFit.expand,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Por dónde se vuelve y de qué centro se trata, siempre a la vista.
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 20, 40, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton.icon(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.chevron_left),
                    label: Text(l10n.sectionCenters),
                  ),
                  if (center != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            center.tradeName,
                            style: text.headlineLarge,
                          ),
                        ),
                        const SizedBox(width: 14),
                        centerStatusTag(l10n, center.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.centerSummary(
                        countries
                                .where(
                                  (country) =>
                                      country.code == center.countryCode,
                                )
                                .firstOrNull
                                ?.name ??
                            center.countryCode,
                        center.currency,
                        DateFormat.yMMMd(locale).format(center.createdOn),
                      ),
                      style: muted,
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(40, 4, 40, 32),
                child: center == null && detail.hasError
                    ? Row(
                        children: [
                          Expanded(
                            child: Text(l10n.centerLoadError, style: muted),
                          ),
                          TextButton(
                            onPressed: () => ref.invalidate(
                              centerDetailProvider(widget.centerId),
                            ),
                            child: Text(l10n.retry),
                          ),
                        ],
                      )
                    : center == null
                    ? const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                CenterStateCard(
                                  center: center,
                                  superadmin: widget.superadmin,
                                ),
                                gap,
                                CenterDataCard(
                                  center: center,
                                  onEdit: () => setState(() => _editing = true),
                                ),
                                gap,
                                CenterBusinessCard(center: center),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                CenterUsageCard(center: center),
                                gap,
                                CenterModulesCard(
                                  center: center,
                                  superadmin: widget.superadmin,
                                ),
                                gap,
                                CenterAccessCard(
                                  center: center,
                                  superadmin: widget.superadmin,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
        if (_editing && center != null)
          Positioned.fill(
            child: EditCenterPanel(
              center: center,
              onClose: () => setState(() => _editing = false),
            ),
          ),
      ],
    );
  }
}
