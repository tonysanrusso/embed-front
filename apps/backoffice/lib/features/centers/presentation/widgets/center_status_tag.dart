import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/center_status.dart';

/// La etiqueta del estado de un centro con la plataforma. Estar en prueba es lo normal al
/// empezar, así que se informa sin pedir nada; suspendido y bloqueado le cortan el paso.
StatusTag centerStatusTag(AppLocalizations l10n, CenterStatus status) =>
    switch (status) {
      CenterStatus.trial => StatusTag(l10n.statusTrial, tone: StatusTone.info),
      CenterStatus.active => StatusTag(
        l10n.statusActive,
        tone: StatusTone.positive,
      ),
      CenterStatus.suspended => StatusTag(
        l10n.statusSuspended,
        tone: StatusTone.critical,
      ),
      CenterStatus.blocked => StatusTag(
        l10n.statusBlocked,
        tone: StatusTone.critical,
      ),
    };
