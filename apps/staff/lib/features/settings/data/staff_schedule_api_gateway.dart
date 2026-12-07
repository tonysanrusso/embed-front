import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../../../core/api/branch_directory.dart';
import '../domain/model/settings_failure.dart';
import '../domain/model/staff_exception.dart';
import '../domain/model/staff_schedule.dart';
import '../domain/model/week_hours.dart';
import '../domain/port/staff_schedule_gateway.dart';
import 'settings_guard.dart';

/// Los turnos y el horario de cada profesional, contra la API de la app.
class StaffScheduleApiGateway implements StaffScheduleGateway {
  const StaffScheduleApiGateway(this._client, this._branches);

  final ApiClient _client;
  final BranchDirectory _branches;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-SHF-4221': SettingsFailureReason.invalid,
    'ERR-SCH-4221': SettingsFailureReason.invalid,
    'ERR-SCH-4222': SettingsFailureReason.invalid,
    'ERR-SHF-409': SettingsFailureReason.shiftNameTaken,
    'ERR-SHF-4222': SettingsFailureReason.shiftInUse,
  };

  @override
  Future<List<WorkShift>> shifts() => guardSettings(_activeShifts);

  @override
  Future<void> addShift(String name, List<OpeningSlot> slots) =>
      guardSettings(() async {
        // Un turno quitado conserva su nombre: añadirlo otra vez es volver a usarlo.
        final retired = (await _allShifts())
            .where((shift) => shift.name.toLowerCase() == name.toLowerCase())
            .where((shift) => !shift.active)
            .firstOrNull;
        final request = dto.ShiftTemplateRequest(
          name: name,
          segments: _segments(slots),
          active: true,
        );
        await _client.send(
          (api) => retired == null
              ? api.getAppSchedulesApi().createShiftTemplate(
                  shiftTemplateRequest: request,
                )
              : api.getAppSchedulesApi().updateShiftTemplate(
                  id: retired.id,
                  shiftTemplateRequest: request,
                ),
        );
      }, reasons: _reasons);

  @override
  Future<void> saveShift(String id, String name, List<OpeningSlot> slots) =>
      guardSettings(
        () => _client.send(
          (api) => api.getAppSchedulesApi().updateShiftTemplate(
            id: id,
            shiftTemplateRequest: dto.ShiftTemplateRequest(
              name: name,
              segments: _segments(slots),
              active: true,
            ),
          ),
        ),
        reasons: _reasons,
      );

  @override
  Future<void> removeShift(String id) => guardSettings(() async {
    // Un turno se guarda entero: lo que no cambia se reenvía como está.
    final shift = (await _allShifts()).firstWhere((shift) => shift.id == id);
    await _client.send(
      (api) => api.getAppSchedulesApi().updateShiftTemplate(
        id: id,
        shiftTemplateRequest: dto.ShiftTemplateRequest(
          name: shift.name,
          segments: shift.segments,
          active: false,
        ),
      ),
    );
  }, reasons: _reasons);

  @override
  Future<StaffSchedule> schedule(String employeeId) => guardSettings(() async {
    final branch = await _branches.main();
    // Del más reciente al más antiguo.
    final patterns = await _client.send(
      (api) => api.getAppSchedulesApi().listSchedulePatterns(id: employeeId),
    );
    final shifts = await _activeShifts();
    final now = branch.now();
    final today = DateTime(now.year, now.month, now.day);
    final mapped = [for (final pattern in patterns) _pattern(pattern)];
    final latest = mapped.firstOrNull;
    return StaffSchedule(
      today: today,
      current: mapped
          .where((pattern) => !pattern.from.isAfter(today))
          .firstOrNull,
      upcoming: latest != null && latest.from.isAfter(today) ? latest : null,
      shifts: shifts,
    );
  });

  @override
  Future<void> assign(String employeeId, StaffPattern pattern) => guardSettings(
    () => _client.send(
      (api) => api.getAppSchedulesApi().assignSchedulePattern(
        id: employeeId,
        schedulePatternRequest: dto.SchedulePatternRequest(
          followsCenter: pattern.followsCenter,
          cycleWeeks: pattern.cycleWeeks,
          validFrom: Branch.dateText(pattern.from),
          days: [
            for (final entry in pattern.days.entries)
              dto.SchedulePatternDay(
                weekIndex: entry.key.$1,
                dayOfWeek: entry.key.$2,
                shiftTemplateId: entry.value,
              ),
          ],
        ),
      ),
    ),
    reasons: _reasons,
  );

  static const _kinds = {
    StaffExceptionKind.vacation: dto.ScheduleExceptionType.VACATION,
    StaffExceptionKind.leave: dto.ScheduleExceptionType.LEAVE,
    StaffExceptionKind.dayOff: dto.ScheduleExceptionType.DAY_OFF,
    StaffExceptionKind.shiftChange: dto.ScheduleExceptionType.SHIFT_CHANGE,
    StaffExceptionKind.extraHours: dto.ScheduleExceptionType.EXTRA_HOURS,
  };

  @override
  Future<StaffExceptions> exceptions(String employeeId) =>
      guardSettings(() async {
        final branch = await _branches.main();
        final now = branch.now();
        final today = DateTime(now.year, now.month, now.day);
        // Un año es lo más que deja mirar el servidor de una vez.
        final found = await _client.send(
          (api) => api.getAppSchedulesApi().listScheduleExceptions(
            from: Branch.dateText(today),
            to: Branch.dateText(DateTime(now.year, now.month, now.day + 365)),
            employeeId: employeeId,
          ),
        );
        return StaffExceptions(
          today: today,
          upcoming: [
            for (final exception in found)
              StaffException(
                id: exception.id,
                data: StaffExceptionData(
                  from: DateTime.parse(exception.startsOn),
                  to: DateTime.parse(exception.endsOn),
                  kind: _kinds.entries
                      .firstWhere((entry) => entry.value == exception.type)
                      .key,
                  shiftId: exception.shiftTemplateId,
                  extra: switch (exception.extraHours) {
                    final hours? => OpeningSlot(
                      opens: _minutes(hours.startsAt),
                      closes: _minutes(hours.endsAt),
                    ),
                    null => null,
                  },
                  reason: exception.reason,
                ),
              ),
          ],
        );
      });

  @override
  Future<void> addException(String employeeId, StaffExceptionData data) =>
      guardSettings(
        () => _client.send(
          (api) => api.getAppSchedulesApi().addScheduleException(
            scheduleExceptionRequest: dto.ScheduleExceptionRequest(
              employeeId: employeeId,
              startsOn: Branch.dateText(data.from),
              endsOn: Branch.dateText(data.to),
              type: _kinds[data.kind]!,
              shiftTemplateId: data.shiftId,
              extraHours: switch (data.extra) {
                final extra? => dto.TimeRange(
                  startsAt: _text(extra.opens),
                  endsAt: _text(extra.closes),
                ),
                null => null,
              },
              reason: data.reason,
            ),
          ),
        ),
        reasons: _reasons,
      );

  @override
  Future<void> removeException(String id) => guardSettings(
    () => _client.send(
      (api) => api.getAppSchedulesApi().removeScheduleException(id: id),
    ),
  );

  @override
  Future<Roster> roster(int weeksAhead) => guardSettings(() async {
    final branch = await _branches.main();
    final now = branch.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1) + Roster.length * weeksAhead,
    );
    final roster = Roster(monday: monday, today: today, days: {});
    final found = await _client.send(
      (api) => api.getAppSchedulesApi().getWorkSchedule(
        from: Branch.dateText(monday),
        to: Branch.dateText(roster.sunday),
      ),
    );
    // Cada día va a su puesto por su fecha, venga en el orden que venga.
    final dates = [
      for (var index = 0; index < Roster.length; index++)
        Branch.dateText(roster.day(index)),
    ];
    for (final day in found) {
      final index = dates.indexOf(day.date);
      if (index < 0) {
        continue;
      }
      final week = roster.days.putIfAbsent(
        day.employeeId,
        () => List.filled(Roster.length, RosterDay.off),
      );
      week[index] = RosterDay(
        kind: switch (day.status) {
          dto.WorkDayStatus.WORKING => RosterDayKind.working,
          dto.WorkDayStatus.VACATION => RosterDayKind.vacation,
          dto.WorkDayStatus.LEAVE => RosterDayKind.leave,
          dto.WorkDayStatus.DAY_OFF => RosterDayKind.dayOff,
          _ => RosterDayKind.off,
        },
        slots: [
          for (final segment in day.segments)
            OpeningSlot(
              opens: _minutes(segment.startsAt),
              closes: _minutes(segment.endsAt),
            ),
        ],
      );
    }
    return roster;
  });

  Future<List<WorkShift>> _activeShifts() async {
    final shifts = await _client.send(
      (api) => api.getAppSchedulesApi().listShiftTemplates(active: true),
    );
    return [for (final shift in shifts) _shift(shift)];
  }

  Future<List<dto.ShiftTemplateResponse>> _allShifts() =>
      _client.send((api) => api.getAppSchedulesApi().listShiftTemplates());

  static WorkShift _shift(dto.ShiftTemplateResponse shift) => WorkShift(
    id: shift.id,
    name: shift.name,
    slots: [
      for (final segment in shift.segments)
        OpeningSlot(
          opens: _minutes(segment.startsAt),
          closes: _minutes(segment.endsAt),
        ),
    ],
  );

  static StaffPattern _pattern(dto.SchedulePatternResponse pattern) {
    final from = DateTime.parse(pattern.validFrom);
    return pattern.followsCenter
        ? StaffPattern.center(from: from)
        : StaffPattern(
            from: from,
            cycleWeeks: pattern.cycleWeeks,
            days: {
              for (final day in pattern.days)
                (day.weekIndex, day.dayOfWeek): day.shiftTemplateId,
            },
          );
  }

  static List<dto.TimeRange> _segments(List<OpeningSlot> slots) => [
    for (final slot in slots)
      dto.TimeRange(startsAt: _text(slot.opens), endsAt: _text(slot.closes)),
  ];

  static int _minutes(String text) {
    final parts = text.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String _text(int minuteOfDay) =>
      '${(minuteOfDay ~/ 60).toString().padLeft(2, '0')}:'
      '${(minuteOfDay % 60).toString().padLeft(2, '0')}';
}
