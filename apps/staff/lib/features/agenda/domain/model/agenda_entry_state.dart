import 'appointment_status.dart';

/// En qué punto está un servicio de una cita, visto desde la agenda.
///
/// Una cita lleva tres estados independientes (visita, servicio y pago). La agenda los
/// resume en uno por servicio: el que dice qué toca hacer ahora con él.
enum AgendaEntryState {
  pendingDeposit,
  booked,
  confirmed,
  arrived,

  /// Ya está en el centro, pero a este servicio le falta su consentimiento firmado: sin
  /// él no puede empezar.
  toSign,
  inProgress,
  toCharge,
  done,
  notPerformed;

  factory AgendaEntryState.of({
    required VisitStatus visit,
    required LineStatus line,
    required PaymentStatus payment,
    bool awaitsConsent = false,
  }) => switch (line) {
    LineStatus.notPerformed => notPerformed,
    LineStatus.inProgress => inProgress,
    LineStatus.completed => payment == PaymentStatus.paid ? done : toCharge,
    LineStatus.pending => switch (visit) {
      VisitStatus.pendingDeposit => pendingDeposit,
      VisitStatus.booked => booked,
      VisitStatus.confirmed => confirmed,
      // La clienta ya está en el centro, aunque este servicio aún no haya empezado.
      VisitStatus.arrived ||
      VisitStatus.inProgress ||
      VisitStatus.completed => awaitsConsent ? toSign : arrived,
      // Con la visita no realizada, ningún servicio queda pendiente.
      VisitStatus.notPerformed => notPerformed,
    },
  };
}
