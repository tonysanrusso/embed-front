/// Estado de la visita de una cita que ocupa agenda. Las canceladas, las que no se
/// presentaron y aquellas en las que no se hizo nada no llegan aquí: ya no ocupan hueco, y
/// lo que dejan dicho está en la ficha de la clienta.
enum VisitStatus {
  pendingDeposit,
  booked,
  confirmed,
  arrived,
  inProgress,

  /// Se hizo al menos uno de sus servicios.
  completed,
}

/// Estado de cada servicio de la cita.
enum LineStatus { pending, inProgress, completed, notPerformed }

/// Estado de pago de la cita. No depende del de los servicios.
enum PaymentStatus { unpaid, depositPaid, paid }
