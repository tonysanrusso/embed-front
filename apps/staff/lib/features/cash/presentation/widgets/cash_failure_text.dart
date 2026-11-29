import '../../../../l10n/app_localizations.dart';
import '../../domain/model/cash_failure.dart';

/// Lo que se le dice a quien lleva la caja cuando algo no ha salido. [fallback] es el
/// texto de lo que se intentaba, para cuando no se sabe más.
String cashFailureText(
  AppLocalizations l10n,
  Object? failure, {
  required String fallback,
}) => switch (failure is CashFailure ? failure.reason : null) {
  CashFailureReason.unreachable => l10n.errorUnreachable,
  CashFailureReason.closed => l10n.cashFailureClosed,
  CashFailureReason.alreadyOpen => l10n.cashFailureAlreadyOpen,
  CashFailureReason.invalidAmount => l10n.cashFailureAmount,
  CashFailureReason.invalidPayment => l10n.cashFailurePayment,
  CashFailureReason.buyerInvalid => l10n.cashFailureBuyer,
  CashFailureReason.discountInvalid => l10n.cashFailureDiscount,
  CashFailureReason.approvalDenied => l10n.cashFailureApproval,
  CashFailureReason.numberTaken => l10n.cashFailureNumberTaken,
  CashFailureReason.emailMissing => l10n.cashFailureEmail,
  CashFailureReason.outdated => l10n.cashFailureOutdated,
  CashFailureReason.centerSuspended => l10n.errorCenterSuspended,
  CashFailureReason.unexpected || null => fallback,
};
