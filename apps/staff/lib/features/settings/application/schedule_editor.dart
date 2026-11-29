import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/distinct_day.dart';
import '../domain/model/week_hours.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final scheduleEditorProvider = Provider<ScheduleEditor>(ScheduleEditor.new);

/// Lo que resulta de cambiar el horario: cómo ha quedado y a cuántas citas ha dejado fuera.
typedef ScheduleChange = ({WeekHours week, int affectedAppointments});

/// Cambia el horario del centro. Las operaciones lanzan `SettingsFailure`.
class ScheduleEditor {
  const ScheduleEditor(this._ref);

  final Ref _ref;

  /// Guarda la semana y mira a cuántas citas ya reservadas ha dejado fuera del horario:
  /// el servidor no las cancela, así que hay que decirlo.
  Future<ScheduleChange> saveWeek(WeekHours week) async {
    final gateway = _ref.read(scheduleGatewayProvider);
    final saved = await gateway.saveWeek(week);
    _ref.invalidate(weekHoursProvider);
    return (
      week: saved,
      affectedAppointments: await gateway.affectedAppointments(),
    );
  }

  /// Cierra el centro unos días y dice a cuántas citas ya reservadas deja fuera.
  Future<int> addClosure({
    required DateTime from,
    required DateTime to,
    String? reason,
  }) async {
    final gateway = _ref.read(scheduleGatewayProvider);
    await gateway.addClosure(from: from, to: to, reason: reason);
    _ref.invalidate(distinctDaysProvider);
    return gateway.affectedAppointmentsBetween(from, to);
  }

  /// Da a un día un horario propio y dice a cuántas citas ya reservadas deja fuera.
  Future<int> saveSpecialDay({
    required DateTime day,
    required List<OpeningSlot> slots,
    String? reason,
  }) async {
    final gateway = _ref.read(scheduleGatewayProvider);
    await gateway.saveSpecialDay(day: day, slots: slots, reason: reason);
    _ref.invalidate(distinctDaysProvider);
    return gateway.affectedAppointmentsBetween(day, day);
  }

  /// Ese día, o ese periodo, vuelve a seguir la semana.
  Future<void> removeDistinctDay(DistinctDay day) async {
    await _ref.read(scheduleGatewayProvider).removeDistinctDay(day);
    _ref.invalidate(distinctDaysProvider);
  }

  /// Decide si el centro abre un feriado, y espera a ver cómo quedan los de ese año.
  Future<void> decideHoliday(Holiday holiday, {required bool open}) async {
    await _ref
        .read(scheduleGatewayProvider)
        .decideHoliday(holiday.id, open: open);
    _ref.invalidate(holidaysProvider(holiday.day.year));
    await _ref.read(holidaysProvider(holiday.day.year).future);
  }
}
