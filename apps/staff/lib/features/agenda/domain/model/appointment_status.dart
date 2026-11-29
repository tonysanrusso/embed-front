/// Estado de la visita de una cita que ocupa agenda. Las canceladas y las que no se
/// presentaron no llegan aquí: ya no ocupan hueco.
enum VisitStatus {
  pendingDeposit,
  booked,
  confirmed,
  arrived,
  inProgress,

  /// Se hizo al menos uno de sus servicios.
  completed,

  /// Vino, pero no se hizo ninguno de sus servicios: no hay nada que cobrar.
  notPerformed,
}

/// Estado de cada servicio de la cita.
enum LineStatus { pending, inProgress, completed, notPerformed }

/// Estado de pago de la cita. No depende del de los servicios.
enum PaymentStatus { unpaid, depositPaid, paid }
