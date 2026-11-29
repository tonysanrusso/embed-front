/// Un paso de la cita que se puede saltar diciendo por qué. El consentimiento no está: es
/// el único que no se puede saltar.
enum SkipStep {
  /// Vale para cualquiera.
  any,
  registration,
  privacyPolicy,
  photoAuthorization,
  healthQuestionnaire,
  photosBefore,
  sessionNotes,
  photosAfter;

  /// Ese paso existe en un centro con esos módulos: el cuestionario y las notas son de la
  /// ficha clínica; la autorización de fotos y las fotos, de las fotos clínicas.
  bool offered({required bool clinicalRecord, required bool clinicalPhotos}) =>
      switch (this) {
        any || registration || privacyPolicy => true,
        healthQuestionnaire || sessionNotes => clinicalRecord,
        photoAuthorization || photosBefore || photosAfter => clinicalPhotos,
      };
}

/// Un motivo de los que el centro ofrece al saltarse un paso.
class SkipReasonEntry {
  const SkipReasonEntry({
    required this.id,
    required this.step,
    required this.description,
  });

  final String id;
  final SkipStep step;
  final String description;
}
