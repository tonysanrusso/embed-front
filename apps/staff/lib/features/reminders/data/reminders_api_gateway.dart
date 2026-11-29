import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/branch_directory.dart';
import '../domain/model/reminder.dart';
import '../domain/model/reminders_failure.dart';
import '../domain/port/reminders_gateway.dart';

/// Los recordatorios de cita, contra la API de la app.
class RemindersApiGateway implements RemindersGateway {
  const RemindersApiGateway(this._client, this._branches);

  final ApiClient _client;
  final BranchDirectory _branches;

  static const _reasons = {
    // No hay recordatorio para esa cita, o la cita ya no existe.
    'ERR-MSG-404': RemindersFailureReason.appointmentGone,
    'ERR-APT-404': RemindersFailureReason.appointmentGone,
    'ERR-CTR-4031': RemindersFailureReason.centerSuspended,
  };

  /// Hace una llamada y traduce lo que falle a `RemindersFailure`.
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const RemindersFailure(RemindersFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw RemindersFailure(
        _reasons[rejection.code] ?? RemindersFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const RemindersFailure(RemindersFailureReason.unexpected);
    }
  }

  @override
  Future<DateTime> today() => _guard(() async {
    final now = (await _branches.main()).now();
    return DateTime(now.year, now.month, now.day);
  });

  @override
  Future<DayReminders> reminders(DateTime day) => _guard(() async {
    final branch = await _branches.main();
    // Una detrás de otra: en paralelo, un fallo llegaría envuelto y sin traducir.
    final reminders = await _client.send(
      (api) =>
          api.getAppMessagesApi().listReminders(date: Branch.dateText(day)),
    );
    final review = await _client.send(
      (api) =>
          api.getAppAgendaReviewApi().getDayReview(date: Branch.dateText(day)),
    );
    // Lo que se puede adelantar de cada cita. Que no haya confirmado ya lo dice el
    // recordatorio.
    final pending = {
      for (final item in review)
        item.appointmentId: {
          for (final what in item.pending)
            ?switch (what) {
              dto.DayReviewPending.NEW_CLIENT => ReminderPending.firstVisit,
              dto.DayReviewPending.INCOMPLETE_RECORD =>
                ReminderPending.incompleteRecord,
              dto.DayReviewPending.UNPAID_DEPOSIT =>
                ReminderPending.unpaidDeposit,
              dto.DayReviewPending.UNCONFIRMED => null,
            },
        },
    };
    return DayReminders([
      for (final reminder in reminders)
        Reminder(
          appointmentId: reminder.appointmentId,
          clientId: reminder.clientId,
          clientName: reminder.clientName,
          startsAt: branch.wallClock(reminder.startsAt),
          services: reminder.services,
          confirmed: reminder.confirmed,
          message: reminder.body,
          whatsappLink: Uri.parse(reminder.whatsappUrl),
          sent: reminder.sent,
          sentAt: switch (reminder.sentAt) {
            final at? => branch.wallClock(at),
            null => null,
          },
          pending: pending[reminder.appointmentId] ?? const {},
        ),
    ]);
  });

  @override
  Future<void> markSent(String appointmentId) => _guard(
    () => _client.send(
      (api) => api.getAppMessagesApi().markReminderSent(id: appointmentId),
    ),
  );

  @override
  Future<void> confirm(String appointmentId) => _guard(
    () => _client.send(
      (api) =>
          api.getAppAppointmentsApi().confirmAppointment(id: appointmentId),
    ),
  );

  @override
  Future<void> unconfirm(String appointmentId) => _guard(
    () => _client.send(
      (api) =>
          api.getAppAppointmentsApi().unconfirmAppointment(id: appointmentId),
    ),
  );
}
