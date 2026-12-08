/// Por qué no se va a hacer la cita de un adelanto: de ello depende lo que es justo hacer
/// con él, y es lo primero que se dice al decidirlo.
enum AppointmentEnding {
  /// La canceló la clienta.
  cancelledByClient,

  /// La canceló el centro: se registró por error o no podía atenderla.
  cancelledByCenter,

  /// La clienta no se presentó.
  noShow,

  /// La clienta vino y no se le hizo nada.
  notPerformed,
}
