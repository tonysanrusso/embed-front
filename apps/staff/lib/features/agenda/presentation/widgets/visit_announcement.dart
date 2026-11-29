import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/visit_action.dart';
import '../../domain/model/visit_outcome.dart';

/// Avisa de lo que deja de verse: una cita cancelada o a la que la clienta no se presentó
/// desaparece del día, y su panel se cierra solo.
void announceVisit(
  BuildContext context,
  VisitAction action,
  VisitOutcome outcome,
) {
  final l10n = AppLocalizations.of(context);
  final message = switch (action) {
    VisitAction.cancel =>
      outcome == VisitOutcome.cancelledLate
          ? l10n.detailCancelledLate
          : l10n.detailCancelled,
    VisitAction.noShow => l10n.detailNoShowDone,
    VisitAction.confirm ||
    VisitAction.unconfirm ||
    VisitAction.arrive ||
    VisitAction.undoArrival => null,
  };
  if (message != null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
