import '../model/reminder.dart';

/// Los recordatorios de cita que recepción envía por WhatsApp. Las operaciones lanzan
/// `RemindersFailure`.
abstract interface class RemindersGateway {
  /// Qué día es hoy en la sede, sin hora.
  Future<DateTime> today();

  /// Las citas de ese día que siguen en pie, por hora, cada una con su mensaje.
  Future<DayReminders> reminders(DateTime day);

  /// Deja apuntado que el recordatorio de esa cita se ha enviado. Hacerlo dos veces no
  /// cambia nada: cuenta el primero.
  Future<void> markSent(String appointmentId);

  /// La clienta ha respondido que viene: su cita queda confirmada.
  Future<void> confirm(String appointmentId);

  /// Se confirmó por error: la cita vuelve a estar sin confirmar.
  Future<void> unconfirm(String appointmentId);
}
