import '../domain/model/client_mode_failure.dart';
import '../domain/model/client_step.dart';
import '../domain/model/client_visit.dart';
import '../domain/model/guardian.dart';
import '../domain/model/questionnaire_answers.dart';

/// Algo de lo que la clienta responde o firma, tal como se guarda en el servidor: de uno
/// en uno.
enum SavedPart {
  privacy,
  photos,
  marketing,
  publicity,
  questionnaire;

  /// La parte en la que queda guardada la respuesta a eso opcional.
  static SavedPart ofOptional(OptionalPermission permission) =>
      switch (permission) {
        OptionalPermission.marketing => SavedPart.marketing,
        OptionalPermission.publicity => SavedPart.publicity,
      };
}

/// Por dónde va la clienta en lo que tiene que hacer con la tablet.
class ClientModeState {
  const ClientModeState({
    this.visit,
    this.index = 0,
    this.busy = false,
    this.ended = false,
    this.refilling = false,
    this.guardian,
    this.answers,
    this.saved = const {},
    this.signedConsents = const {},
    this.failure,
  });

  /// Lo que le queda por hacer; `null` mientras se carga o si no se ha podido cargar.
  final ClientVisit? visit;

  /// La pantalla en la que está, contando desde cero.
  final int index;

  /// Se está guardando lo que acaba de responder.
  final bool busy;

  /// No ha aceptado la política de privacidad y no puede seguir sola: devuelve la tablet.
  final bool ended;

  /// Tenía un cuestionario vigente y ha preferido rellenarlo de nuevo: lo firma al final.
  final bool refilling;

  /// Quien acompaña a una clienta menor de edad, desde que se identifica; `null` si la
  /// clienta es mayor de edad.
  final Guardian? guardian;

  /// Lo que ha respondido al rellenar el cuestionario entero, a la espera de su firma.
  final QuestionnaireAnswers? answers;

  /// Lo que ya está guardado en el servidor. Si una pantalla guarda varias cosas y alguna
  /// falla, las que entraron no se repiten ni se dejan cambiar.
  final Set<SavedPart> saved;

  /// Los servicios de la cita cuyo consentimiento ya está firmado y guardado.
  final Set<String> signedConsents;

  /// Por qué no se ha podido cargar o guardar lo último; `null` si todo va bien.
  final ClientModeFailure? failure;

  /// Las pantallas por las que pasa; vacía mientras se carga.
  List<ClientStep> get steps => visit?.steps(refilling: refilling) ?? const [];

  /// La pantalla que tiene delante; `null` mientras se carga y cuando ya no le queda nada
  /// por hacer con la tablet.
  ClientStep? get step {
    final steps = this.steps;
    return ended || index >= steps.length ? null : steps[index];
  }

  ClientModeState copyWith({
    int? index,
    bool? busy,
    bool? ended,
    bool? refilling,
    Guardian? guardian,
    QuestionnaireAnswers? answers,
    Set<SavedPart>? saved,
    Set<String>? signedConsents,
    required ClientModeFailure? failure,
  }) => ClientModeState(
    visit: visit,
    index: index ?? this.index,
    busy: busy ?? this.busy,
    ended: ended ?? this.ended,
    refilling: refilling ?? this.refilling,
    guardian: guardian ?? this.guardian,
    answers: answers ?? this.answers,
    saved: saved ?? this.saved,
    signedConsents: signedConsents ?? this.signedConsents,
    failure: failure,
  );
}
