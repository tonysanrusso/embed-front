import 'photo_moment.dart';
import 'visit_step.dart';

/// El flujo guiado de una cita: sus pasos, en el orden en que se recorren, qué servicios
/// tienen ya su consentimiento y a cuáles les falta el cuestionario de salud.
class VisitFlow {
  const VisitFlow({
    required this.steps,
    required this.consentSigned,
    this.questionnaireMissing = const {},
  });

  final List<VisitStep> steps;

  /// Servicios que piden el cuestionario de salud mientras sigue sin responder ni omitir.
  /// Hasta entonces no se pueden iniciar; los demás de la cita no esperan por él.
  final Set<String> questionnaireMissing;

  /// Servicios que no requieren consentimiento o que ya lo tienen firmado en esta cita.
  /// Sin él no se pueden iniciar.
  final Set<String> consentSigned;

  /// Lo que hay que resolver antes de que la clienta pase a cabina.
  List<VisitStep> get beforeCabin =>
      steps.where((step) => step.beforeCabin).toList();

  /// A su ficha le faltan datos que sus servicios de hoy exigen: documento y fecha de
  /// nacimiento. Los completa recepción.
  bool get registrationPending => steps.any(
    (step) => step.pending && step.kind == VisitStepKind.registrationData,
  );

  /// Hay algo que la clienta tiene que hacer con la tablet en la mano.
  bool get awaitsClient => steps.any((step) => step.pending && step.forClient);

  /// Ese servicio lleva notas de sesión, estén ya escritas o no.
  bool takesNotes(String lineId) => steps.any(
    (step) => step.lineId == lineId && step.kind == VisitStepKind.sessionNotes,
  );

  /// A ese servicio le faltan las notas de su sesión.
  bool notesPending(String lineId) => steps.any(
    (step) =>
        step.pending &&
        step.lineId == lineId &&
        step.kind == VisitStepKind.sessionNotes,
  );

  /// El paso de las fotos de ese servicio en ese momento; `null` si no las lleva.
  VisitStep? photosStep(String lineId, PhotoMoment moment) {
    final kind = switch (moment) {
      PhotoMoment.before => VisitStepKind.photosBefore,
      PhotoMoment.after => VisitStepKind.photosAfter,
    };
    return steps
        .where((step) => step.lineId == lineId && step.kind == kind)
        .firstOrNull;
  }

  /// A ese servicio le faltan sus fotos de ese momento.
  bool photosPending(String lineId, PhotoMoment moment) =>
      photosStep(lineId, moment)?.pending ?? false;

  /// A la clienta se le ha pedido en esta cita que autorice las fotos de sus sesiones y aún
  /// no ha respondido. Mientras tanto no se le hacen: que no haya dicho que no, no es un sí.
  bool get photosAwaitAnswer => steps.any(
    (step) => step.pending && step.kind == VisitStepKind.photoAuthorization,
  );

  /// Ya se pueden hacer las fotos que le faltan a ese servicio en ese momento.
  bool photosDue(String lineId, PhotoMoment moment) =>
      photosPending(lineId, moment) && !photosAwaitAnswer;

  /// A la clienta le queda algo por hacer antes de pasar a cabina para ese servicio: algo
  /// de la visita entera o el consentimiento de ese servicio.
  bool holdsBack(String lineId) => beforeCabin.any(
    (step) => step.pending && (step.lineId == null || step.lineId == lineId),
  );

  /// Pasos de antes de cabina que se pueden omitir con motivo.
  List<VisitStep> get skippable =>
      beforeCabin.where((step) => step.skippable).toList();
}
