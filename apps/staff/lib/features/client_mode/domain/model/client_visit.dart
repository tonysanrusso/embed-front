import 'client_step.dart';
import 'consent_document.dart';

/// Lo que la clienta de una cita tiene que hacer en la tablet, solo con lo que le falta.
class ClientVisit {
  const ClientVisit({
    required this.clientName,
    required this.minor,
    this.permissions,
    this.questionnaire,
    this.consents = const [],
  });

  final String clientName;

  /// Es menor de edad: firma también su madre, su padre o su tutor.
  final bool minor;

  /// Lo que le falta por responder sobre sus datos; `null` si nada.
  final PermissionsStep? permissions;

  /// El cuestionario de salud, si la cita lo tiene pendiente.
  final QuestionnaireStep? questionnaire;

  /// Los consentimientos de hoy que aún no ha firmado.
  final List<ConsentDocument> consents;

  /// Cómo se la saluda.
  String get firstName => clientName.split(' ').first;

  /// Las pantallas por las que pasa, en orden: sus datos, el cuestionario y, si hay algo
  /// que firmar, una sola firma al final. Si es menor de edad y le queda algo, lo primero
  /// es que quien la acompaña se identifique.
  ///
  /// Quien tiene un cuestionario vigente lo confirma sin firmar; con [refilling] ha
  /// preferido rellenarlo de nuevo, y entonces también lo firma.
  List<ClientStep> steps({bool refilling = false}) {
    final questionnaire = this.questionnaire;
    final signsQuestionnaire =
        questionnaire != null && (!questionnaire.confirmable || refilling);
    final pending = <ClientStep>[
      ?permissions,
      ?questionnaire,
      if (signsQuestionnaire || consents.isNotEmpty)
        SignStep(questionnaire: signsQuestionnaire, consents: consents),
    ];
    return minor && pending.isNotEmpty
        ? [const GuardianStep(), ...pending]
        : pending;
  }
}
