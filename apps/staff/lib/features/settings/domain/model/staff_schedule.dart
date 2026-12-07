import 'week_hours.dart';

/// Un turno de los que tiene definidos el centro: «Mañana», de 9:00 a 15:00.
class WorkShift {
  const WorkShift({required this.id, required this.name, required this.slots});

  final String id;
  final String name;

  /// Sus tramos; más de uno si es partido.
  final List<OpeningSlot> slots;
}

/// El horario de una profesional desde un día: o trabaja cuando abre el centro, o tiene
/// uno propio, hecho de turnos, que se repite cada cierto número de semanas.
class StaffPattern {
  const StaffPattern({
    required this.from,
    required this.cycleWeeks,
    required this.days,
  }) : followsCenter = false;

  const StaffPattern.center({required this.from})
    : followsCenter = true,
      cycleWeeks = 1,
      days = const {};

  /// Con cuántas semanas como mucho se arma una rotación en la app.
  static const maxCycleWeeks = 4;

  /// El primer día en que rige.
  final DateTime from;
  final bool followsCenter;

  /// 1 si todas las semanas son iguales; 2 o más si rota. La semana 1 es la de [from].
  final int cycleWeeks;

  /// El turno de cada día: la clave es (semana del ciclo, día de la semana del 1 al 7).
  /// Un día que no está es libre.
  final Map<(int, int), String> days;

  /// Un horario propio tiene que trabajar algún día.
  bool get valid => followsCenter || days.isNotEmpty;

  /// Dice lo mismo que [other], empiece cuando empiece.
  bool sameAs(StaffPattern? other) =>
      other != null &&
      other.followsCenter == followsCenter &&
      other.cycleWeeks == cycleWeeks &&
      other.days.length == days.length &&
      other.days.entries.every((entry) => days[entry.key] == entry.value);
}

/// Los horarios de una profesional, con los turnos entre los que se elige.
class StaffSchedule {
  const StaffSchedule({
    required this.today,
    required this.current,
    required this.upcoming,
    required this.shifts,
  });

  /// El día de hoy en la sede.
  final DateTime today;

  /// El que rige hoy; `null` si su primer horario empieza más adelante.
  final StaffPattern? current;

  /// El que empezará a regir, si ya se le ha puesto uno para más adelante.
  final StaffPattern? upcoming;

  /// Los turnos en uso del centro.
  final List<WorkShift> shifts;

  /// El último que se le ha puesto: de él se parte para cambiarlo.
  StaffPattern? get latest => upcoming ?? current;
}

/// Qué hace alguien un día del cuadrante: trabaja, no le toca, o una ausencia le libra.
enum RosterDayKind { working, off, vacation, leave, dayOff }

/// Un día de alguien en el cuadrante.
class RosterDay {
  const RosterDay({required this.kind, this.slots = const []});

  /// No trabaja y no hay más que decir: es lo que vale para quien no sale en lo leído.
  static const off = RosterDay(kind: RosterDayKind.off);

  final RosterDayKind kind;

  /// Los tramos en los que trabaja, en orden; vacía si no trabaja.
  final List<OpeningSlot> slots;
}

/// El cuadrante de una semana: qué horario hace cada persona cada día, ya con su patrón
/// y sus ausencias aplicados.
class Roster {
  const Roster({required this.monday, required this.today, required this.days});

  /// Los días de una semana.
  static const length = 7;

  /// El lunes de esa semana y el día de hoy, en la sede.
  final DateTime monday;
  final DateTime today;

  /// Los siete días de cada persona, de lunes a domingo, por su identificador.
  final Map<String, List<RosterDay>> days;

  DateTime get sunday => day(length - 1);

  /// El día que ocupa ese puesto en la semana: 0, el lunes.
  DateTime day(int index) =>
      DateTime(monday.year, monday.month, monday.day + index);

  /// La semana de esa persona. Quien no tiene horario no trabaja ningún día.
  List<RosterDay> of(String employeeId) =>
      days[employeeId] ?? List.filled(length, RosterDay.off);

  /// Trabaja algún día de esa semana.
  bool works(String employeeId) =>
      of(employeeId).any((day) => day.kind == RosterDayKind.working);
}
