/// Lo que se hace con la sesión de un servicio fuera del panel de la cita, a pantalla
/// completa.
enum SessionTask {
  /// Las fotos de antes de empezar.
  photosBefore,

  /// Cerrarla: finalizar el servicio con sus notas y sus fotos de después, o completar lo
  /// que quedó pendiente si ya se finalizó.
  close,

  /// Registrar su consentimiento firmado en papel, con foto del documento.
  paperConsent,
}
