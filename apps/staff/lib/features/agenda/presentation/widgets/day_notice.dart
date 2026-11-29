import 'package:embed_shared/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/day_opening.dart';
import '../../domain/model/minute_span.dart';

/// Lo que hay que decir de un día que no es corriente: que el centro cierra y por qué, que
/// es feriado o que abre con otro horario. `null` si es un día como cualquier otro.
String? dayNotice(AppLocalizations l10n, DayOpening opening) {
  final hours = _hours(l10n, opening.hours);
  return switch ((opening.kind, opening.occasion)) {
    (DayOpeningKind.closure, null) => l10n.agendaClosure,
    (DayOpeningKind.closure, final reason?) => l10n.agendaClosureBecause(
      reason,
    ),
    (DayOpeningKind.holiday, final name?) => l10n.agendaHolidayClosed(name),
    (DayOpeningKind.holiday, null) ||
    (DayOpeningKind.closed, _) => l10n.agendaClosed,
    (DayOpeningKind.open, null) =>
      opening.ownHours ? l10n.agendaOwnHours(hours) : null,
    // Lo que se llama así es su horario propio o, si abre como siempre, el feriado.
    (DayOpeningKind.open, final name?) =>
      opening.ownHours
          ? l10n.agendaOwnHoursBecause(hours, name)
          : l10n.agendaHolidayOpen(name),
  };
}

/// «de 9:00 a 13:00 y de 16:00 a 20:00».
String _hours(AppLocalizations l10n, List<MinuteSpan> hours) {
  final spans = [
    for (final span in hours)
      l10n.agendaHoursSpan(_clock(span.start), _clock(span.end)),
  ];
  return switch (spans) {
    [final only] => only,
    [...final first, final last] => l10n.agendaHoursAnd(first.join(', '), last),
    [] => '',
  };
}

String _clock(int minute) =>
    '${minute ~/ 60}:${(minute % 60).toString().padLeft(2, '0')}';

/// La franja que, encima de la rejilla, dice lo que ese día tiene de particular.
class DayNoticeStrip extends StatelessWidget {
  const DayNoticeStrip({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        color: AppColors.warningSoft,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.warning, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
