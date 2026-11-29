/// Cómo ha quedado la cita después de una acción sobre su visita.
enum VisitOutcome {
  /// Hecho, sin más.
  done,

  /// Cancelada con menos antelación de la que pide el centro: cuenta como falta para la
  /// clienta. Lo decide el servidor.
  cancelledLate,
}
