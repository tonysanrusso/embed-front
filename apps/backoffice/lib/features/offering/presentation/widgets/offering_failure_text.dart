import '../../../../l10n/app_localizations.dart';
import '../../domain/model/offering_failure.dart';

/// Lo que se le dice a quien usa el panel cuando no sale algo de lo que se ofrece a los
/// centros. [nameTaken] es cómo se dice que ya hay otro igual, y [fallback] el texto de lo
/// que se intentaba, para cuando no se sabe más.
String offeringFailureText(
  AppLocalizations l10n,
  OfferingFailure failure, {
  required String nameTaken,
  required String fallback,
}) => switch (failure.reason) {
  OfferingFailureReason.unreachable => l10n.errorUnreachable,
  OfferingFailureReason.nameTaken => nameTaken,
  OfferingFailureReason.invalid => l10n.offeredInvalid,
  OfferingFailureReason.unexpected => fallback,
};
