import 'agenda_column.dart';
import 'agenda_day.dart';
import 'minute_span.dart';
import 'professional.dart';

/// Una semana de la agenda, de lunes a domingo, día a día.
class AgendaWeek {
  const AgendaWeek({required this.monday, required this.days});

  /// Cuántos días tiene.
  static const length = 7;

  /// El lunes de la semana en la que cae [day].
  static DateTime mondayOf(DateTime day) => DateTime.utc(
    day.year,
    day.month,
    day.day - (day.weekday - DateTime.monday),
  );

  /// Su lunes (medianoche UTC de esa fecha, como los días de la agenda).
  final DateTime monday;

  /// Sus siete días, en orden.
  final List<AgendaDay> days;

  /// El día que hace ese número, del 0 (lunes) al 6 (domingo).
  DateTime dayAt(int index) =>
      DateTime.utc(monday.year, monday.month, monday.day + index);

  /// Si ese día cae en esta semana.
  bool contains(DateTime day) => mondayOf(day) == monday;

  /// Quienes tienen algo esa semana —un turno, una cita o un bloqueo—, por nombre.
  List<Professional> get professionals {
    final found = <String, Professional>{};
    for (final day in days) {
      for (final column in day.columns) {
        found.putIfAbsent(column.professional.id, () => column.professional);
      }
    }
    return found.values.toList()
      ..sort((a, b) => a.fullName.compareTo(b.fullName));
  }

  /// La columna de alguien un día; `null` si ese día no tiene turno ni nada apuntado.
  AgendaColumn? columnOf(int index, String professionalId) => days[index]
      .columns
      .where((column) => column.professional.id == professionalId)
      .firstOrNull;

  /// El tramo que hay que pintar para que quepa toda la semana. Un día sin nada (el
  /// centro cierra y nadie tiene turno) no lo alarga.
  MinuteSpan get visibleSpan {
    final spans = [
      for (final day in days)
        if (day.opening.span != null || day.columns.isNotEmpty) day.visibleSpan,
    ];
    if (spans.isEmpty) {
      return days.first.visibleSpan;
    }
    return MinuteSpan(
      spans.map((span) => span.start).reduce((a, b) => a < b ? a : b),
      spans.map((span) => span.end).reduce((a, b) => a > b ? a : b),
    );
  }
}
