import 'client_question.dart';
import 'consent_document.dart';
import 'treatment_questions.dart';

/// Una pantalla de las que la clienta ve con la tablet en la mano antes de pasar a cabina.
sealed class ClientStep {
  const ClientStep();
}

/// La clienta es menor de edad: quien la acompaña dice quién es, porque firma con ella todo
/// lo que venga después. No se guarda por sí solo: va con cada respuesta y cada firma.
final class GuardianStep extends ClientStep {
  const GuardianStep();
}

/// Algo que el centro le ofrece y ella acepta o no, sin que nada de su cita dependa de ello.
enum OptionalPermission {
  /// Recibir novedades y promociones del centro.
  marketing,

  /// Que el centro publique su imagen en redes y publicidad.
  publicity,
}

/// Lo que el centro le pide sobre sus datos, en una sola pantalla y como decisiones
/// separadas: aceptar la política de privacidad, autorizar o no las fotos de sus sesiones
/// y, si el centro lo ofrece, lo opcional. Solo trae lo que aún no ha respondido.
final class PermissionsStep extends ClientStep {
  const PermissionsStep({
    this.privacyText,
    this.asksPhotos = false,
    this.photosText,
    this.marketingText,
    this.publicityText,
  }) : assert(
         privacyText != null ||
             asksPhotos ||
             marketingText != null ||
             publicityText != null,
         'sin nada que preguntar no hay pantalla',
       );

  /// La política de privacidad que el centro tiene publicada; `null` si ya la respondió.
  final String? privacyText;

  /// Le falta decir si autoriza las fotos. Las dos respuestas valen.
  final bool asksPhotos;

  /// Lo que el centro tiene publicado sobre las fotos; `null` si no ha publicado nada.
  final String? photosText;

  /// Lo que el centro publica sobre sus novedades y promociones; `null` si no lo ofrece o
  /// ella ya lo respondió alguna vez.
  final String? marketingText;

  /// Lo que el centro publica sobre usar su imagen en redes y publicidad; `null` si no lo
  /// ofrece o ella ya lo respondió alguna vez.
  final String? publicityText;

  /// Lo opcional que se le pregunta, con su texto. Se responde sí o no: las dos respuestas
  /// valen, y no se le vuelve a preguntar.
  Map<OptionalPermission, String> get optional => {
    OptionalPermission.marketing: ?marketingText,
    OptionalPermission.publicity: ?publicityText,
  };

  bool get asksPrivacy => privacyText != null;

  /// Cuántas decisiones tiene delante.
  int get decisions =>
      (asksPrivacy ? 1 : 0) + (asksPhotos ? 1 : 0) + optional.length;
}

/// Responde el cuestionario de salud y las preguntas de sus tratamientos de hoy.
final class QuestionnaireStep extends ClientStep {
  const QuestionnaireStep({
    required this.confirmable,
    required this.questions,
    required this.previousAnswers,
    required this.treatments,
    this.introduction,
  });

  /// Tiene uno vigente: le basta con confirmar que nada ha cambiado, sin firmar. Si no,
  /// lo rellena entero y lo firma al final.
  final bool confirmable;
  final String? introduction;

  /// Las del cuestionario general del centro.
  final List<ClientQuestion> questions;

  /// Lo que respondió la última vez, por pregunta. Vacío si nunca lo ha rellenado.
  final Map<String, String> previousAnswers;
  final List<TreatmentQuestions> treatments;

  /// Están respondidas todas las preguntas obligatorias del cuestionario general.
  bool answered(Map<String, String> answers) =>
      questions.every((question) => question.answeredIn(answers));

  /// Están respondidas todas las obligatorias de cada tratamiento. [answers] va por
  /// servicio de la cita.
  bool treatmentsAnswered(Map<String, Map<String, String>> answers) =>
      treatments.every(
        (treatment) => treatment.questions.every(
          (question) =>
              question.answeredIn(answers[treatment.lineId] ?? const {}),
        ),
      );
}

/// Lo último: revisa lo que firma y lo firma todo de una vez. La misma firma se guarda con
/// cada documento.
final class SignStep extends ClientStep {
  const SignStep({required this.questionnaire, required this.consents});

  /// Firma el cuestionario de salud, porque lo ha rellenado entero.
  final bool questionnaire;

  /// El consentimiento de cada servicio de la cita que lo pide.
  final List<ConsentDocument> consents;
}
