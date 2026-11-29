import '../../../l10n/app_localizations.dart';
import '../domain/model/access_failure.dart';
import '../domain/model/session_cut.dart';

/// Texto con el que se le cuenta a la persona por qué no ha salido bien una acción.
///
/// Devuelve `null` cuando no hay nada que decir en esa pantalla: la sesión se ha cortado y
/// la app ya está mostrando otra.
String? accessFailureText(AppLocalizations l10n, AccessFailure failure) =>
    switch (failure.reason) {
      AccessFailureReason.wrongPin => l10n.errorWrongPin,
      AccessFailureReason.pinLocked => l10n.errorPinLocked,
      AccessFailureReason.notAnAdministrator => l10n.errorNotAdministrator,
      AccessFailureReason.identityFailed => l10n.errorIdentityFailed,
      AccessFailureReason.currentPinWrong => l10n.errorCurrentPinWrong,
      AccessFailureReason.pinInUse => l10n.errorPinInUse,
      AccessFailureReason.centerSuspended => l10n.errorCenterSuspended,
      AccessFailureReason.unreachable => l10n.errorUnreachable,
      AccessFailureReason.unexpected => l10n.errorUnexpected,
      AccessFailureReason.sessionCut => null,
    };

/// Texto con el que la pantalla de PIN explica por qué el servidor cerró la sesión
/// anterior. Los otros dos cortes llevan a pantallas propias.
String? sessionCutText(AppLocalizations l10n, SessionCut? cut) => switch (cut) {
  SessionCut.employeeChanged => l10n.noticeEmployeeChanged,
  SessionCut.expired => l10n.noticeSessionExpired,
  SessionCut.deviceUnlinked || SessionCut.centerBlocked || null => null,
};
