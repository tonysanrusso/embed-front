import '../../../../l10n/app_localizations.dart';
import '../../domain/model/panel_team_failure.dart';

/// Lo que se le dice a quien lleva el equipo cuando algo no sale.
String panelTeamFailureText(AppLocalizations l10n, PanelTeamFailure failure) =>
    switch (failure.reason) {
      PanelTeamFailureReason.unreachable => l10n.errorUnreachable,
      PanelTeamFailureReason.emailTaken => l10n.panelTeamEmailTaken,
      PanelTeamFailureReason.notPending => l10n.panelTeamNotPending,
      PanelTeamFailureReason.self => l10n.panelTeamSelf,
      PanelTeamFailureReason.gone => l10n.panelTeamGone,
      PanelTeamFailureReason.invalid => l10n.panelTeamInvalid,
      PanelTeamFailureReason.forbidden => l10n.panelTeamForbidden,
      PanelTeamFailureReason.unexpected => l10n.panelTeamSaveError,
    };
