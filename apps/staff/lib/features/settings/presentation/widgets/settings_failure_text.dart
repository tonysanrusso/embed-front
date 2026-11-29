import '../../../../l10n/app_localizations.dart';
import '../../domain/model/settings_failure.dart';

/// Lo que se le dice a quien usa la app cuando algo de los ajustes no ha salido.
/// [taxIdName] es cómo se llama en el país el documento del contribuyente.
String settingsFailureText(
  AppLocalizations l10n,
  Object? failure, {
  String? taxIdName,
}) => switch (failure is SettingsFailure ? failure.reason : null) {
  SettingsFailureReason.unreachable => l10n.errorUnreachable,
  SettingsFailureReason.importFileInvalid => l10n.importFileInvalid,
  SettingsFailureReason.importColumnsMissing => l10n.importColumnsMissing,
  SettingsFailureReason.importTooManyRows => l10n.importTooManyRows,
  SettingsFailureReason.invalid => l10n.settingsInvalid,
  SettingsFailureReason.taxIdInvalid => l10n.businessTaxIdInvalid(
    taxIdName ?? l10n.businessTaxIdGeneric,
  ),
  SettingsFailureReason.taxIdTaken => l10n.businessTaxIdTaken(
    taxIdName ?? l10n.businessTaxIdGeneric,
  ),
  SettingsFailureReason.centerSuspended => l10n.errorCenterSuspended,
  SettingsFailureReason.emailTaken => l10n.teamEmailTaken,
  SettingsFailureReason.lastAdmin => l10n.teamLastAdmin,
  SettingsFailureReason.documentInvalid => l10n.teamDocumentInvalid,
  SettingsFailureReason.hasAppointments => l10n.teamHasAppointments,
  SettingsFailureReason.pinTaken => l10n.teamPinTaken,
  SettingsFailureReason.levelNameTaken => l10n.teamLevelNameTaken,
  SettingsFailureReason.levelInUse => l10n.teamLevelInUse,
  SettingsFailureReason.shiftNameTaken => l10n.teamShiftNameTaken,
  SettingsFailureReason.shiftInUse => l10n.teamShiftInUse,
  SettingsFailureReason.catalogNameTaken => l10n.catalogNameTaken,
  SettingsFailureReason.categoryInUse => l10n.catalogCategoryInUse,
  SettingsFailureReason.resourceNameTaken => l10n.resourcesNameTaken,
  SettingsFailureReason.resourceInUse => l10n.resourcesInUse,
  SettingsFailureReason.templateNameTaken => l10n.documentsNameTaken,
  SettingsFailureReason.templateInUse => l10n.documentsInUseError,
  SettingsFailureReason.templatePublished => l10n.documentPublishedError,
  SettingsFailureReason.skipReasonTaken => l10n.skipReasonTaken,
  SettingsFailureReason.unexpected || null => l10n.settingsSaveError,
};
