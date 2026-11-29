import '../model/distinct_day.dart';
import '../model/week_hours.dart';

/// El horario del centro. Las operaciones lanzan `SettingsFailure`.
abstract interface class ScheduleGateway {
  Future<WeekHours> week();

  /// Sustituye el horario de la semana entera y devuelve cómo ha quedado.
  Future<WeekHours> saveWeek(WeekHours week);

  /// Cuántas citas de las próximas dos semanas han quedado fuera del horario. Cambiarlo
  /// no las cancela: hay que moverlas a mano.
  Future<int> affectedAppointments();

  /// Lo mismo, pero de unos días concretos, los dos incluidos: los de un cierre, una
  /// ausencia o un bloqueo, que se suelen apuntar con más de dos semanas de antelación.
  Future<int> affectedAppointmentsBetween(DateTime from, DateTime to);

  /// Los días por delante que no siguen la semana, con el día de hoy en la sede.
  Future<DistinctDays> distinctDays();

  /// Cierra el centro del primer día al último, los dos incluidos.
  Future<void> addClosure({
    required DateTime from,
    required DateTime to,
    String? reason,
  });

  /// Da a un día un horario propio, o sustituye el que tuviera.
  Future<void> saveSpecialDay({
    required DateTime day,
    required List<OpeningSlot> slots,
    String? reason,
  });

  /// Ese día, o ese periodo, vuelve a seguir la semana.
  Future<void> removeDistinctDay(DistinctDay day);

  /// Los feriados del país en ese año, por fecha.
  Future<List<Holiday>> holidays(int year);

  /// Decide si el centro abre ese feriado con el horario de su día de la semana.
  Future<void> decideHoliday(String holidayId, {required bool open});
}
