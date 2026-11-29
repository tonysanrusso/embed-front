import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../../../core/api/branch_directory.dart';
import '../domain/model/distinct_day.dart';
import '../domain/model/settings_failure.dart';
import '../domain/model/week_hours.dart';
import '../domain/port/schedule_gateway.dart';
import 'settings_guard.dart';

/// El horario del centro, contra la API del back. En el contrato las horas viajan como
/// texto `HH:mm`; aquí, en minutos desde la medianoche.
class ScheduleApiGateway implements ScheduleGateway {
  const ScheduleApiGateway(this._client, this._branches);

  static const _reasons = {
    'ERR-BRN-4221': SettingsFailureReason.invalid,
    'ERR-BRN-4222': SettingsFailureReason.invalid,
    'ERR-BRN-4224': SettingsFailureReason.invalid,
  };

  final ApiClient _client;
  final BranchDirectory _branches;

  @override
  Future<WeekHours> week() => guardSettings(() async {
    final branch = await _branches.main();
    final hours = await _client.send(
      (api) => api.getAppBranchesApi().getOpeningHours(id: branch.id),
    );
    return _week(hours);
  });

  @override
  Future<WeekHours> saveWeek(WeekHours week) => guardSettings(() async {
    final branch = await _branches.main();
    final saved = await _client.send(
      (api) => api.getAppBranchesApi().replaceOpeningHours(
        id: branch.id,
        weeklyOpeningHours: dto.WeeklyOpeningHours(
          slots: [
            for (final day in WeekHours.weekdays)
              for (final slot in week.slotsOf(day))
                dto.OpeningHoursSlot(
                  dayOfWeek: day,
                  opensAt: _text(slot.opens),
                  closesAt: _text(slot.closes),
                ),
          ],
        ),
      ),
    );
    return _week(saved);
  }, reasons: _reasons);

  @override
  Future<int> affectedAppointments() => guardSettings(() async {
    // Sin fechas, el servidor mira las dos próximas semanas.
    final affected = await _client.send(
      (api) => api.getAppAgendaReviewApi().listAffectedAppointments(),
    );
    return affected.length;
  });

  @override
  Future<int> affectedAppointmentsBetween(
    DateTime from,
    DateTime to,
  ) => guardSettings(() async {
    var count = 0;
    var first = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    // El servidor mira como mucho 62 días de una vez: se le pide por tramos.
    while (!first.isAfter(end)) {
      final limit = DateTime(first.year, first.month, first.day + 59);
      final last = limit.isAfter(end) ? end : limit;
      final affected = await _client.send(
        (api) => api.getAppAgendaReviewApi().listAffectedAppointments(
          from: Branch.dateText(first),
          to: Branch.dateText(last),
        ),
      );
      count += affected.length;
      first = DateTime(last.year, last.month, last.day + 1);
    }
    return count;
  });

  @override
  Future<DistinctDays> distinctDays() => guardSettings(() async {
    final branch = await _branches.main();
    final closures = await _client.send(
      (api) => api.getAppBranchesApi().listClosures(id: branch.id),
    );
    final specialDays = await _client.send(
      (api) => api.getAppBranchesApi().listSpecialDays(id: branch.id),
    );
    final now = branch.now();
    return DistinctDays(
      today: DateTime(now.year, now.month, now.day),
      all: [
        for (final closure in closures)
          DistinctDay.closure(
            id: closure.id,
            from: DateTime.parse(closure.startsOn),
            to: DateTime.parse(closure.endsOn),
            reason: closure.reason,
          ),
        for (final special in specialDays)
          DistinctDay.hours(
            day: DateTime.parse(special.date),
            slots: [
              for (final slot in special.slots)
                OpeningSlot(
                  opens: _minutes(slot.opensAt),
                  closes: _minutes(slot.closesAt),
                ),
            ],
            reason: special.reason,
          ),
      ],
    );
  });

  @override
  Future<void> addClosure({
    required DateTime from,
    required DateTime to,
    String? reason,
  }) => guardSettings(() async {
    final branch = await _branches.main();
    await _client.send(
      (api) => api.getAppBranchesApi().addClosure(
        id: branch.id,
        closureCreateRequest: dto.ClosureCreateRequest(
          startsOn: Branch.dateText(from),
          endsOn: Branch.dateText(to),
          reason: reason,
        ),
      ),
    );
  }, reasons: _reasons);

  @override
  Future<void> saveSpecialDay({
    required DateTime day,
    required List<OpeningSlot> slots,
    String? reason,
  }) => guardSettings(() async {
    final branch = await _branches.main();
    await _client.send(
      (api) => api.getAppBranchesApi().saveSpecialDay(
        id: branch.id,
        date: Branch.dateText(day),
        specialDayRequest: dto.SpecialDayRequest(
          reason: reason,
          slots: [
            for (final slot in slots)
              dto.DayHoursSlot(
                opensAt: _text(slot.opens),
                closesAt: _text(slot.closes),
              ),
          ],
        ),
      ),
    );
  }, reasons: _reasons);

  @override
  Future<void> removeDistinctDay(DistinctDay day) => guardSettings(() async {
    final branch = await _branches.main();
    final closureId = day.closureId;
    await _client.send(
      (api) => closureId != null
          ? api.getAppBranchesApi().removeClosure(
              id: branch.id,
              closureId: closureId,
            )
          : api.getAppBranchesApi().removeSpecialDay(
              id: branch.id,
              date: Branch.dateText(day.from),
            ),
    );
  });

  @override
  Future<List<Holiday>> holidays(int year) => guardSettings(() async {
    final branch = await _branches.main();
    final holidays = await _client.send(
      (api) =>
          api.getAppBranchesApi().listBranchHolidays(id: branch.id, year: year),
    );
    return [
      for (final holiday in holidays)
        Holiday(
          id: holiday.holidayId,
          day: DateTime.parse(holiday.date),
          name: holiday.name,
          open: holiday.open,
        ),
    ]..sort((a, b) => a.day.compareTo(b.day));
  });

  @override
  Future<void> decideHoliday(String holidayId, {required bool open}) =>
      guardSettings(() async {
        final branch = await _branches.main();
        await _client.send(
          (api) => api.getAppBranchesApi().decideBranchHoliday(
            id: branch.id,
            holidayId: holidayId,
            branchHolidayDecisionRequest: dto.BranchHolidayDecisionRequest(
              open: open,
            ),
          ),
        );
      });

  static WeekHours _week(dto.WeeklyOpeningHours hours) => WeekHours({
    for (final day in WeekHours.weekdays)
      day: [
        for (final slot in hours.slots)
          if (slot.dayOfWeek == day)
            OpeningSlot(
              opens: _minutes(slot.opensAt),
              closes: _minutes(slot.closesAt),
            ),
      ],
  });

  static int _minutes(String text) {
    final parts = text.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String _text(int minuteOfDay) =>
      '${(minuteOfDay ~/ 60).toString().padLeft(2, '0')}:'
      '${(minuteOfDay % 60).toString().padLeft(2, '0')}';
}
