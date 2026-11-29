import '../../../../l10n/app_localizations.dart';
import '../../domain/model/visit_step.dart';

/// Cómo se llama un paso de la cita. El consentimiento lleva el nombre de su servicio.
String visitStepLabel(
  AppLocalizations l10n,
  VisitStep step,
  Map<String, String> serviceNames,
) => switch (step.kind) {
  VisitStepKind.registrationData => l10n.stepRegistrationData,
  VisitStepKind.privacyPolicy => l10n.stepPrivacyPolicy,
  VisitStepKind.photoAuthorization => l10n.stepPhotoAuthorization,
  VisitStepKind.healthQuestionnaire => l10n.stepHealthQuestionnaire,
  VisitStepKind.consent => l10n.stepConsent(serviceNames[step.lineId] ?? ''),
  VisitStepKind.photosBefore => l10n.stepPhotosBefore,
  VisitStepKind.sessionNotes => l10n.stepSessionNotes,
  VisitStepKind.photosAfter => l10n.stepPhotosAfter,
};
