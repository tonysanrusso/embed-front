import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/agenda_appointment.dart';
import '../../domain/model/appointment_status.dart';
import '../../domain/model/visit_outcome.dart';

/// Lo que toca cuando una cita deja de estar en pie: se cancela, la clienta no se
/// presenta o se va sin que se le haga nada. La Agenda y «Mi día» hacen lo mismo.
///
/// La cita desaparece del día y su panel se cierra solo, así que se dice lo que ha
/// pasado. Si tenía el adelanto pagado, se ve qué pasa con él ([onDepositLeft], `null` si
/// quien mira no lleva la caja). Y el hueco que deja se ofrece a quien espera uno
/// ([onSlotFreed]).
void afterVisit(
  BuildContext context,
  VisitOutcome outcome, {
  required AgendaAppointment appointment,
  required void Function(AgendaAppointment appointment, VisitOutcome outcome)?
  onDepositLeft,
  required ValueChanged<AgendaAppointment> onSlotFreed,
}) {
  final l10n = AppLocalizations.of(context);
  final message = switch (outcome) {
    VisitOutcome.done => null,
    VisitOutcome.cancelledOnTime => l10n.detailCancelled,
    VisitOutcome.cancelledLate => l10n.detailCancelledLate,
    VisitOutcome.cancelledByCenter => l10n.detailCancelledByCenter,
    VisitOutcome.noShow => l10n.detailNoShowDone,
    VisitOutcome.notPerformed => l10n.detailNotPerformedDone,
  };
  if (message == null) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  // La cita ya no está, pero su adelanto sigue cobrado.
  if (appointment.payment == PaymentStatus.depositPaid) {
    onDepositLeft?.call(appointment, outcome);
  }
  if (outcome.freesSlot) {
    onSlotFreed(appointment);
  }
}
