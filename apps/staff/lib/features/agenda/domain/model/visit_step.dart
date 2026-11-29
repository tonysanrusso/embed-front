/// Qué pide un paso del flujo de una cita.
enum VisitStepKind {
  /// Faltan datos de la clienta para el registro que exigen sus servicios.
  registrationData,

  /// La clienta acepta la política de privacidad del centro.
  privacyPolicy,

  /// La clienta acepta o rechaza las fotos de sus sesiones.
  photoAuthorization,

  /// La clienta rellena el cuestionario de salud, o confirma que nada ha cambiado.
  healthQuestionnaire,

  /// La clienta firma el consentimiento de un servicio. Es el único que no se omite.
  consent,

  /// Fotos de antes del servicio.
  photosBefore,

  /// Notas de la profesional al finalizar.
  sessionNotes,

  /// Fotos de después del servicio.
  photosAfter,
}

/// Quién hace un paso.
enum VisitStepActor { frontDesk, client, professional }

/// Cómo está un paso.
enum VisitStepStatus { pending, done, skipped }

/// Un paso del flujo guiado de una cita. Salen de lo que piden sus servicios y de lo que a
/// la clienta le falta, y aparecen cuando llega.
class VisitStep {
  const VisitStep({
    required this.id,
    required this.kind,
    required this.actor,
    required this.status,
    this.lineId,
  });

  final String id;

  /// El servicio al que pertenece; `null` si es de la visita entera.
  final String? lineId;
  final VisitStepKind kind;
  final VisitStepActor actor;
  final VisitStepStatus status;

  bool get pending => status == VisitStepStatus.pending;

  /// Lo hace la clienta, con la tablet en la mano.
  bool get forClient => actor == VisitStepActor.client;

  /// Se puede omitir, con motivo. El consentimiento, nunca: ningún rol se lo salta.
  bool get skippable => pending && kind != VisitStepKind.consent;

  /// Va antes de que la clienta pase a cabina: datos, autorizaciones, cuestionario y
  /// consentimiento. Las fotos y las notas son de la sesión.
  bool get beforeCabin =>
      kind == VisitStepKind.registrationData ||
      kind == VisitStepKind.privacyPolicy ||
      kind == VisitStepKind.photoAuthorization ||
      kind == VisitStepKind.healthQuestionnaire ||
      kind == VisitStepKind.consent;
}
