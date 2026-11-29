/// Cómo está el cuestionario de salud de una clienta.
enum QuestionnaireState {
  /// Nunca lo ha rellenado.
  missing,

  /// Lo tiene vigente.
  valid,

  /// Ha pasado el plazo del centro: toca rellenarlo de nuevo.
  expired,
}

/// De dónde sale una alerta de su ficha.
enum AlertKind {
  /// Una alergia, anotada a mano.
  allergy,

  /// Una contraindicación, anotada a mano.
  contraindication,

  /// Una respuesta de su cuestionario de salud: no se retira a mano.
  questionnaire,
}

/// Una alerta activa de su ficha: lo que hay que tener en cuenta antes de atenderla.
class ClinicalAlert {
  const ClinicalAlert({
    required this.id,
    required this.kind,
    required this.description,
  });

  final String id;
  final AlertKind kind;
  final String description;

  /// La anotó alguien del centro, que también puede retirarla.
  bool get manual => kind != AlertKind.questionnaire;
}

/// Lo que respondió a una pregunta de su cuestionario de salud.
class HealthAnswer {
  const HealthAnswer({
    required this.question,
    required this.answer,
    required this.alert,
  });

  final String question;
  final String answer;

  /// Es una respuesta de las que avisan a quien la atiende.
  final bool alert;
}

/// Una prueba de alergia que se le hizo.
class AllergyTest {
  const AllergyTest({
    required this.testedOn,
    required this.result,
    this.substance,
  });

  final DateTime testedOn;
  final String? substance;
  final String result;
}

/// Un documento que firmó: un consentimiento o su cuestionario de salud.
class SignedDocument {
  const SignedDocument({
    required this.id,
    required this.consent,
    required this.signedAt,
    required this.onPaper,
    this.serviceName,
    this.guardianName,
  });

  final String id;

  /// El servicio de la cita en el que se firmó un consentimiento.
  final String? serviceName;

  /// Es un consentimiento; si no, es su cuestionario de salud.
  final bool consent;
  final DateTime signedAt;

  /// Se firmó en papel y se fotografió: su archivo es esa foto. Si no, se firmó en la
  /// tablet y su archivo es un PDF.
  final bool onPaper;

  /// Quien firmó con ella, si era menor de edad.
  final String? guardianName;
}

/// Las notas que su profesional dejó de una sesión.
class SessionNoteEntry {
  const SessionNoteEntry({
    required this.complete,
    required this.values,
    this.serviceName,
    this.writtenAt,
    this.observations,
  });

  /// De qué servicio es, con su variante si la llevaba.
  final String? serviceName;

  /// Cuándo se dieron por terminadas o, si siguen a medias, cuándo se tocaron por última
  /// vez.
  final DateTime? writtenAt;

  /// Su profesional las dio por terminadas.
  final bool complete;

  /// Lo apuntado en cada campo que el centro definió para ese servicio.
  final List<({String label, String value})> values;
  final String? observations;
}

/// Una foto de una sesión.
class SessionPhoto {
  const SessionPhoto({
    required this.id,
    required this.appointmentId,
    required this.before,
    required this.takenAt,
  });

  final String id;
  final String appointmentId;

  /// Es de antes del servicio; si no, de después.
  final bool before;
  final DateTime takenAt;
}

/// Las fotos de una visita: las de antes y las de después, por orden.
class PhotoVisit {
  const PhotoVisit({required this.before, required this.after});

  final List<SessionPhoto> before;
  final List<SessionPhoto> after;

  /// Cuándo se hizo la primera foto de la visita.
  DateTime get day => [
    ...before,
    ...after,
  ].map((photo) => photo.takenAt).reduce((a, b) => a.isBefore(b) ? a : b);
}

/// La ficha clínica de una clienta. La lee quien tiene permiso clínico, y cada consulta
/// queda registrada.
class ClinicalRecord {
  const ClinicalRecord({
    required this.alerts,
    required this.questionnaire,
    required this.answers,
    required this.allergyTests,
    required this.notes,
    required this.photos,
    this.questionnaireValidUntil,
  });

  /// Sus alertas activas.
  final List<ClinicalAlert> alerts;

  final QuestionnaireState questionnaire;

  /// Hasta cuándo vale su cuestionario, si lo tiene vigente.
  final DateTime? questionnaireValidUntil;

  /// Lo que respondió en su último cuestionario completo.
  final List<HealthAnswer> answers;
  final List<AllergyTest> allergyTests;

  /// Las notas de sus sesiones, de la más reciente a la más antigua.
  final List<SessionNoteEntry> notes;
  final List<SessionPhoto> photos;

  /// Sus fotos por visita, de la más reciente a la más antigua.
  List<PhotoVisit> get photoVisits {
    final byVisit = <String, List<SessionPhoto>>{};
    for (final photo in [
      ...photos,
    ]..sort((a, b) => a.takenAt.compareTo(b.takenAt))) {
      byVisit.putIfAbsent(photo.appointmentId, () => []).add(photo);
    }
    return [
      for (final visit in byVisit.values)
        PhotoVisit(
          before: visit.where((photo) => photo.before).toList(),
          after: visit.where((photo) => !photo.before).toList(),
        ),
    ]..sort((a, b) => b.day.compareTo(a.day));
  }
}
