import 'week_hours.dart';

/// Una fecha, o un periodo, en que el centro no sigue su semana: o está cerrado
/// (vacaciones, inventario) o abre con un horario propio (la víspera de fiesta que se
/// cierra antes, el domingo de campaña).
class DistinctDay {
  /// Un periodo cerrado, del primer día al último, los dos incluidos.
  const DistinctDay.closure({
    required String id,
    required this.from,
    required this.to,
    required this.reason,
  }) : closureId = id,
       slots = const [];

  /// Un día que abre con sus propios tramos.
  const DistinctDay.hours({
    required DateTime day,
    required this.slots,
    required this.reason,
  }) : from = day,
       to = day,
       closureId = null;

  /// El identificador del cierre; `null` si es un día con horario propio.
  final String? closureId;
  final DateTime from;
  final DateTime to;
  final String? reason;

  /// Los tramos en los que abre; vacío si está cerrado.
  final List<OpeningSlot> slots;

  bool get closed => closureId != null;

  bool covers(DateTime day) => !day.isBefore(from) && !day.isAfter(to);
}

/// Los días distintos que el centro tiene por delante, en el orden en que llegan.
class DistinctDays {
  DistinctDays({required this.today, required List<DistinctDay> all})
    : upcoming = List.unmodifiable(
        all.where((day) => !day.to.isBefore(today)).toList()..sort((a, b) {
          final byDate = a.from.compareTo(b.from);
          // El mismo día, primero el cierre: es el que manda.
          return byDate != 0 ? byDate : (a.closed ? 0 : 1) - (b.closed ? 0 : 1);
        }),
      );

  /// Hoy en la sede, sin hora.
  final DateTime today;

  /// Los que no han pasado todavía.
  final List<DistinctDay> upcoming;

  /// Lo que manda ese día por encima de la semana y del feriado: un cierre, si lo hay, y
  /// si no su horario propio; `null` si es un día como los demás.
  DistinctDay? over(DateTime day) =>
      upcoming
          .where((other) => other.closed && other.covers(day))
          .firstOrNull ??
      upcoming.where((other) => !other.closed && other.covers(day)).firstOrNull;

  /// Ese día con horario propio cae dentro de un cierre, que es el que manda.
  bool shadowed(DistinctDay day) => !day.closed && over(day.from) != day;
}

/// Un feriado del país y lo que el centro ha decidido hacer ese día.
class Holiday {
  const Holiday({
    required this.id,
    required this.day,
    required this.name,
    required this.open,
  });

  final String id;
  final DateTime day;
  final String name;

  /// Abre con el horario de su día de la semana. Por defecto, cierra.
  final bool open;
}
