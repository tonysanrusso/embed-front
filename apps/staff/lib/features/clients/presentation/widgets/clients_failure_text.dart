import '../../../../l10n/app_localizations.dart';
import '../../domain/model/clients_failure.dart';

/// Lo que se le dice a quien usa la app cuando algo de las clientas no ha salido.
/// [fallback] es el texto de lo que se intentaba, para cuando no se sabe más.
String clientsFailureText(
  AppLocalizations l10n,
  Object? failure, {
  required String fallback,
}) => switch (failure is ClientsFailure ? failure.reason : null) {
  ClientsFailureReason.unreachable => l10n.errorUnreachable,
  ClientsFailureReason.gone => l10n.clientGone,
  ClientsFailureReason.documentInvalid => l10n.clientFormDocumentInvalid,
  ClientsFailureReason.centerSuspended => l10n.errorCenterSuspended,
  ClientsFailureReason.creditInvalid => l10n.clientCreditInvalid,
  ClientsFailureReason.cashClosed => l10n.cashFailureClosed,
  ClientsFailureReason.openAppointments => l10n.clientHasOpenAppointments,
  ClientsFailureReason.onWaitlist => l10n.clientIsWaiting,
  ClientsFailureReason.hasCredit => l10n.clientHasCredit,
  ClientsFailureReason.tagNameTaken => l10n.tagNameTaken,
  ClientsFailureReason.authorizationTextMissing => l10n.authTextMissing,
  ClientsFailureReason.guardianRequired => l10n.authGuardianRequired,
  ClientsFailureReason.unexpected || null => fallback,
};
