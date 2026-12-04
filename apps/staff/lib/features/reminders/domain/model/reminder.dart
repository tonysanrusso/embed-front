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

  /// Tiene algo que resolver antes de que llegue: datos que faltan o un adelanto sin
  /// pagar. La primera visita no es algo que resolver.
  bool get toSettle =>
      pending.contains(ReminderPending.incompleteRecord) ||
      pending.contains(ReminderPending.unpaidDeposit);
}

/// Qué citas de un día se miran: todas, o solo las que piden algo.
enum ReminderFilter {
  all,

  /// Las que quedan por avisar.
  unsent,

  /// Las que aún no han dicho que vienen.
  unconfirmed,

  /// Las que tienen algo que resolver antes de que lleguen.
  toSettle,
}

/// Las citas de un día que están por llegar, por hora.
class DayReminders {
  const DayReminders(this.all);

  final List<Reminder> all;

  /// Las de ese filtro, por hora.
  List<Reminder> only(ReminderFilter filter) => [
    for (final reminder in all)
      if (switch (filter) {
        ReminderFilter.all => true,
        ReminderFilter.unsent => !reminder.sent,
        ReminderFilter.unconfirmed => !reminder.confirmed,
        ReminderFilter.toSettle => reminder.toSettle,
      })
        reminder,
  ];

  /// Cuántas hay de ese filtro.
  int count(ReminderFilter filter) => only(filter).length;
}
