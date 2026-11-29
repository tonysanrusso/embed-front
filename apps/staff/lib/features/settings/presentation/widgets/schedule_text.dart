import 'package:intl/intl.dart';

import '../../../../core/ui/clock_text.dart';
import '../../domain/model/week_hours.dart';

/// Un día como se lee en una lista: «jue, 24 dic 2026».
String dayLabel(String locale, DateTime day) =>
    DateFormat.yMMMEd(locale).format(day);

/// Un periodo: un solo día, o del primero al último.
String rangeLabel(String locale, DateTime from, DateTime to) => from == to
    ? dayLabel(locale, from)
    : '${DateFormat.MMMd(locale).format(from)} – ${DateFormat.yMMMd(locale).format(to)}';

/// Unos tramos como se leen: «09:00 – 14:00 · 16:00 – 20:00».
String hoursLabel(List<OpeningSlot> slots) => [
  for (final slot in slots)
    '${clockText(slot.opens)} – ${clockText(slot.closes)}',
].join(' · ');

/// Un rato con su día y sus horas: «mar, 1 dic 2026 · 10:00 – 12:00» si cabe en un día, o
/// «lun, 23 nov 2026 · 09:00 → vie, 27 nov 2026 · 20:00» si dura varios.
String spanLabel(String locale, DateTime from, DateTime to) {
  String clock(DateTime moment) => clockText(moment.hour * 60 + moment.minute);
  final sameDay =
      from.year == to.year && from.month == to.month && from.day == to.day;
  return sameDay
      ? '${dayLabel(locale, from)} · ${clock(from)} – ${clock(to)}'
      : '${dayLabel(locale, from)} · ${clock(from)} → '
            '${dayLabel(locale, to)} · ${clock(to)}';
}

/// El nombre de un día de la semana, del 1 (lunes) al 7 (domingo): «Lunes».
String weekdayName(String locale, int day) => toBeginningOfSentenceCase(
  // El 1 de enero de 2024 fue lunes.
  DateFormat.EEEE(locale).format(DateTime(2024, 1, day)),
);
