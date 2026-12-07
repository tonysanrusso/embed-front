import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/cash_ports.dart';

/// La caja de un vistazo, para quien la lleva y está en otra pantalla: si está abierta,
/// cuánto efectivo hay, y lo que toca hacer con ella (abrirla por la mañana, cerrarla al
/// acabar). No hace nada por sí misma: lleva a la caja.
class CashGlance extends ConsumerWidget {
  const CashGlance({required this.dayOver, required this.onOpen, super.key});

  /// No queda nada por atender ni por cobrar hoy: es el momento de cerrarla.
  final bool dayOver;

  /// Lleva a la caja.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(cashSessionProvider);
    final open = session.value;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    final List<Widget> lines;
    // Lo que toca hacer con ella ahora, si toca algo.
    String? action;
    if (session.isLoading && !session.hasValue) {
      // Aún no se sabe: se guarda el sitio, sin decir nada que luego haya que desdecir.
      lines = const [SizedBox(height: 24)];
    } else if (session.hasError && !session.hasValue) {
      lines = [Text(l10n.cashGlanceError, style: muted)];
    } else if (open == null) {
      // Cerrada con el día hecho es como tiene que estar; antes, hay que abrirla.
      lines = [
        StatusTag(
          l10n.cashGlanceClosed,
          tone: dayOver ? StatusTone.neutral : StatusTone.attention,
        ),
        if (!dayOver) ...[
          const SizedBox(height: 10),
          Text(l10n.cashGlanceNeedsOpening, style: muted),
        ],
      ];
      action = dayOver ? null : l10n.cashOpen;
    } else {
      lines = [
        open.openedToday
            ? StatusTag(l10n.statusOpen, tone: StatusTone.active)
            // Se quedó abierta de otro día: se dice de cuál.
            : StatusTag(
                l10n.cashGlanceOpenSince(
                  DateFormat.MMMEd(
                    Localizations.localeOf(context).toLanguageTag(),
                  ).format(open.openedAt),
                ),
                tone: StatusTone.attention,
              ),
        const SizedBox(height: 12),
        Text(
          moneyText(open.expectedCash, open.currency),
          style: text.headlineMedium?.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 2),
        Text(
          !open.openedToday
              ? l10n.cashGlanceStale
              : dayOver
              ? l10n.cashGlanceDayOver
              : l10n.cashGlanceInCash,
          style: muted,
        ),
      ];
      action = dayOver || !open.openedToday ? l10n.cashCloseAction : null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.cashGlanceTitle, style: text.labelSmall),
        const SizedBox(height: 10),
        Material(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...lines,
                        if (action != null) ...[
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: onOpen,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                            child: Text(action),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.inkMuted),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
