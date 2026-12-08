import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/client_visits.dart';

/// En qué está una cita, para su etiqueta: qué dice y con qué tono. La reservada que aún
/// está por llegar no lleva ninguna.
(String, StatusTone)? visitStateTag(AppLocalizations l10n, ClientVisit visit) =>
    switch (visit.state) {
      VisitState.awaitingDeposit => (
        l10n.clientVisitAwaitingDeposit,
        StatusTone.attention,
      ),
      VisitState.inCenter => (l10n.clientVisitInCenter, StatusTone.highlight),
      VisitState.cancelled => (l10n.clientVisitCancelled, StatusTone.inactive),
      VisitState.cancelledByCenter => (
        l10n.clientVisitCancelledByCenter,
        StatusTone.inactive,
      ),
      VisitState.noShow => (l10n.clientVisitNoShow, StatusTone.critical),
      VisitState.notPerformed => (
        l10n.clientVisitNothingDone,
        StatusTone.inactive,
      ),
      // Reservada y ya pasada: nadie dijo si vino.
      VisitState.reserved when !visit.ahead => (
        l10n.clientVisitUnclosed,
        StatusTone.attention,
      ),
      VisitState.reserved => null,
      VisitState.attended => (l10n.stateDone, StatusTone.positive),
    };
