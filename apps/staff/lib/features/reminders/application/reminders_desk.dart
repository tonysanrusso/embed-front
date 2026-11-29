import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/links/link_opener.dart';
import '../domain/model/reminder.dart';
import '../domain/model/reminders_failure.dart';
import 'reminders_ports.dart';

// No se descarta al dejar de mirarlo: abrir WhatsApp saca de la app y, al volver, todavía
// tiene que poner al día lo que se ve.
final remindersDeskProvider = Provider<RemindersDesk>(RemindersDesk.new);

/// Lo que recepción hace con los recordatorios. Las operaciones lanzan `RemindersFailure`.
class RemindersDesk {
  const RemindersDesk(this._ref);

  final Ref _ref;

  /// Abre WhatsApp con el mensaje ya escrito y deja el recordatorio como enviado. Si no
  /// se puede abrir, no lo apunta. Uno ya enviado se vuelve a abrir sin apuntar nada.
  Future<void> send(Reminder reminder, DateTime day) async {
    if (!await _ref.read(linkOpenerProvider)(reminder.whatsappLink)) {
      throw const RemindersFailure(RemindersFailureReason.cannotOpen);
    }
    if (!reminder.sent) {
      await _ref
          .read(remindersGatewayProvider)
          .markSent(reminder.appointmentId);
      _ref.invalidate(dayRemindersProvider(day));
    }
  }

  /// La clienta ha respondido que viene.
  Future<void> confirm(Reminder reminder, DateTime day) async {
    await _ref.read(remindersGatewayProvider).confirm(reminder.appointmentId);
    _ref.invalidate(dayRemindersProvider(day));
  }

  /// Se confirmó por error: vuelve a estar sin confirmar.
  Future<void> unconfirm(Reminder reminder, DateTime day) async {
    await _ref.read(remindersGatewayProvider).unconfirm(reminder.appointmentId);
    _ref.invalidate(dayRemindersProvider(day));
  }
}
