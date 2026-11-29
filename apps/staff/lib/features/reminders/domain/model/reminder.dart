/// Algo de una cita que se puede dejar listo antes de que llegue la clienta.
enum ReminderPending {
  /// Es su primera visita.
  firstVisit,

  /// Algún servicio exige la ficha completa y le faltan el documento o la fecha de
  /// nacimiento.
  incompleteRecord,

  /// La cita sigue esperando su adelanto.
  unpaidDeposit,
}

/// Una cita que está por llegar: a quién, de qué, el recordatorio ya escrito y si se
/// envió, y lo que le falta por dejar listo.
class Reminder {
  const Reminder({
    required this.appointmentId,
    required this.clientId,
    required this.clientName,
    required this.startsAt,
    required this.services,
    required this.confirmed,
    required this.message,
    required this.whatsappLink,
    required this.sent,
    required this.sentAt,
    required this.pending,
  });

  final String appointmentId;
  final String clientId;
  final String clientName;

  /// Cuándo es la cita, en el reloj de la sede.
  final DateTime startsAt;

  /// Los servicios de la cita, en su orden.
  final List<String> services;

  /// La clienta ya ha dicho que viene.
  final bool confirmed;

  /// El mensaje ya escrito para esa cita. Enviado, es el que salió.
  final String message;

  /// El enlace que abre WhatsApp con su número y el mensaje ya puesto.
  final Uri whatsappLink;

  /// Recepción ya lo ha enviado.
  final bool sent;

  /// Cuándo, en el reloj de la sede; `null` si no se ha enviado.
  final DateTime? sentAt;

  /// Lo que se puede adelantar de esa cita, además de avisarla y de que confirme.
  final Set<ReminderPending> pending;
}

/// Las citas de un día que están por llegar, por hora.
class DayReminders {
  const DayReminders(this.all);

  final List<Reminder> all;

  /// Cuántas quedan por avisar.
  int get unsent => all.where((reminder) => !reminder.sent).length;

  /// Cuántas tienen algo que resolver antes de que lleguen: datos que faltan o un
  /// adelanto sin pagar. La primera visita no es algo que resolver.
  int get toSettle => all
      .where(
        (reminder) =>
            reminder.pending.contains(ReminderPending.incompleteRecord) ||
            reminder.pending.contains(ReminderPending.unpaidDeposit),
      )
      .length;
}
