import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/model/agenda_entry_state.dart';

/// Qué significa cada estado de una cita en la agenda: de ahí salen el color de su
/// tarjeta y el de su etiqueta, los mismos que en el resto de la app.
StatusTone entryTone(AgendaEntryState state) => switch (state) {
  AgendaEntryState.booked => StatusTone.neutral,
  AgendaEntryState.confirmed => StatusTone.info,
  AgendaEntryState.arrived => StatusTone.highlight,
  AgendaEntryState.inProgress => StatusTone.active,
  // Lo que pide algo a recepción antes de seguir: el adelanto, la firma o el cobro.
  AgendaEntryState.pendingDeposit ||
  AgendaEntryState.toSign ||
  AgendaEntryState.toCharge => StatusTone.attention,
  AgendaEntryState.done => StatusTone.positive,
  AgendaEntryState.notPerformed => StatusTone.inactive,
};

/// Nombre con el que se muestra cada estado.
String entryStateLabel(AppLocalizations l10n, AgendaEntryState state) =>
    switch (state) {
      AgendaEntryState.pendingDeposit => l10n.statePendingDeposit,
      AgendaEntryState.booked => l10n.stateBooked,
      AgendaEntryState.confirmed => l10n.stateConfirmed,
      AgendaEntryState.arrived => l10n.stateArrived,
      AgendaEntryState.toSign => l10n.stateToSign,
      AgendaEntryState.inProgress => l10n.stateInProgress,
      AgendaEntryState.toCharge => l10n.stateToCharge,
      AgendaEntryState.done => l10n.stateDone,
      AgendaEntryState.notPerformed => l10n.stateNotPerformed,
    };
