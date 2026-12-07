import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/center_status.dart';

/// Hasta cuándo tiene un centro lo suyo. La fecha va siempre como texto; lo que vence
/// pronto o ya venció lleva además su etiqueta delante.
class CenterUntil extends StatelessWidget {
  const CenterUntil({
    required this.center,
    required this.today,
    required this.dates,
    this.style,
    super.key,
  });

  final CenterDeadline center;
  final DateTime today;
  final DateFormat dates;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phrase = Text(_phrase(l10n), style: style);
    final tag = _tag(l10n);
    if (tag == null) return phrase;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [tag, phrase],
    );
  }

  String _phrase(AppLocalizations l10n) {
    final date = center.until;
    if (date == null) {
      return center.status == CenterStatus.active
          ? l10n.untilNoPayment
          : l10n.centerNoDate;
    }
    final day = dates.format(date);
    return center.status == CenterStatus.trial
        ? l10n.untilTrial(day)
        : l10n.untilPaid(day);
  }

  /// Solo si pide atención: ya venció, corta el paso; vence hoy o pronto, se avisa.
  StatusTag? _tag(AppLocalizations l10n) {
    if (!center.needsAttention(today)) return null;
    final left = center.daysLeft(today)!;
    if (left < 0) {
      return StatusTag(
        center.status == CenterStatus.trial
            ? l10n.untilTagTrialEnded
            : l10n.untilTagPaidOverdue,
        tone: StatusTone.critical,
      );
    }
    return StatusTag(
      left == 0 ? l10n.untilTagToday : l10n.untilTagSoon(left),
      tone: StatusTone.attention,
    );
  }
}
