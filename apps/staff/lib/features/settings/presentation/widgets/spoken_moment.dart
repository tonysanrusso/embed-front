import 'package:intl/intl.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';

/// Un momento pasado como se dice de palabra: «hoy, 18:20», «ayer, 09:05» o «el 8 nov
/// 2026». Ayer es el día anterior, aunque hayan pasado menos de 24 horas.
String spokenMoment(
  AppLocalizations l10n,
  String locale,
  DateTime moment,
  DateTime now,
) {
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(moment.year, moment.month, moment.day)).inDays;
  final time = clockText(moment.hour * 60 + moment.minute);
  return switch (days) {
    0 => l10n.momentToday(time),
    1 => l10n.momentYesterday(time),
    _ => l10n.momentOn(DateFormat.yMMMd(locale).format(moment)),
  };
}
