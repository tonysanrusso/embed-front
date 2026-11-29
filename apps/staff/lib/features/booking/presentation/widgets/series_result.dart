import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/booking_failure.dart';
import '../../domain/model/booking_series.dart';
import '../booking_messages.dart';

/// Lo que ha salido de reservar una cita que se repite: cuáles se han reservado y cuáles
/// no cabían, con su motivo, para reservarlas aparte.
class SeriesResult extends StatelessWidget {
  const SeriesResult({required this.series, required this.onDone, super.key});

  final BookingSeries series;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final total = series.occurrences.length;
    final missing = total - series.booked;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
          child: Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    missing == 0
                        ? l10n.seriesAllBooked(total)
                        : l10n.seriesSomeBooked(series.booked, total),
                    style: text.headlineMedium,
                  ),
                  if (missing > 0) ...[
                    const SizedBox(height: 6),
                    Text(l10n.seriesMissing(missing), style: text.bodyLarge),
                  ],
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        for (final occurrence in series.occurrences)
                          _row(l10n, text, locale, occurrence),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton(
                      onPressed: onDone,
                      child: Text(l10n.seriesDone),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    AppLocalizations l10n,
    TextTheme text,
    String locale,
    SeriesOccurrence occurrence,
  ) {
    final reason = occurrence.notBooked;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.seriesWhen(
                      DateFormat.yMMMMEEEEd(locale).format(occurrence.day),
                      clockText(occurrence.startMinute),
                    ),
                    style: text.titleMedium,
                  ),
                  // Por qué no se ha reservado, para reservarla aparte.
                  if (reason != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      reason == BookingFailureReason.slotGone
                          ? l10n.seriesNoRoom
                          : bookingFailureText(l10n, BookingFailure(reason)),
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            reason == null
                ? StatusTag(l10n.seriesBooked, tone: StatusTone.positive)
                : StatusTag(l10n.seriesNotBooked, tone: StatusTone.critical),
          ],
        ),
      ),
    );
  }
}
