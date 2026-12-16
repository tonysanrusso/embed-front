import '../../../../l10n/app_localizations.dart';
import '../../domain/model/centers_failure.dart';

/// Lo que se le dice a quien usa el panel cuando algo de los centros no ha salido.
/// [fallback] es el texto de lo que se intentaba, para cuando no se sabe más.
String centersFailureText(
  AppLocalizations l10n,
  CentersFailure failure, {
  required String fallback,
}) => switch (failure.reason) {
  CentersFailureReason.unreachable => l10n.errorUnreachable,
  CentersFailureReason.emailTaken => l10n.centerEmailTaken,
  CentersFailureReason.countryUnknown => l10n.centerCountryUnknown,
  CentersFailureReason.invalid => l10n.centerInvalid,
  CentersFailureReason.forbidden => l10n.centerForbidden,
  CentersFailureReason.administratorGone => l10n.centerAccessGone,
  CentersFailureReason.invitationAccepted => l10n.centerAccessAlreadyIn,
  CentersFailureReason.centerGone => l10n.centerGone,
  CentersFailureReason.nameMismatch => l10n.centerDeleteNameMismatch,
  CentersFailureReason.unexpected => fallback,
};
