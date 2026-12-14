import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/clinical_record.dart';
import 'record_block.dart';

/// Lo que ha firmado la clienta: qué, de qué servicio, cuándo y cómo. Va aparte de la ficha
/// clínica: un centro sin ella también pide consentimientos.
class ClientDocumentsView extends ConsumerWidget {
  const ClientDocumentsView({
    required this.clientId,
    required this.onOpen,
    required this.onOpenVisit,
    super.key,
  });

  final String clientId;

  /// Abre ese documento firmado a pantalla completa.
  final ValueChanged<SignedDocument> onOpen;

  /// Abre el detalle de la cita en la que se firmó un documento.
  final ValueChanged<String> onOpenVisit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: RecordBlock(
        title: l10n.clinicalDocuments,
        value: ref.watch(signedDocumentsProvider(clientId)),
        builder: (documents) => _Documents(
          documents: documents,
          onOpen: onOpen,
          onOpenVisit: onOpenVisit,
        ),
      ),
    );
  }
}

class _Documents extends StatelessWidget {
  const _Documents({
    required this.documents,
    required this.onOpen,
    required this.onOpenVisit,
  });

  final List<SignedDocument> documents;
  final ValueChanged<SignedDocument> onOpen;
  final ValueChanged<String> onOpenVisit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    if (documents.isEmpty) {
      return Text(l10n.clinicalNoDocuments, style: muted);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, document) in documents.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Un consentimiento se reconoce por su servicio; el cuestionario, por sí.
                      Text(
                        document.consent
                            ? document.serviceName ?? l10n.documentConsent
                            : l10n.documentQuestionnaire,
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (document.consent && document.serviceName != null)
                            l10n.documentConsent,
                          DateFormat.yMMMd(locale).format(document.signedAt),
                          if (document.guardianName case final guardian?)
                            l10n.documentWithGuardian(guardian),
                        ].join(' · '),
                        style: muted,
                      ),
                      // Un consentimiento que vale para más citas dice hasta cuándo.
                      if (document.validUntil case final until?)
                        Text(
                          document.expired
                              ? l10n.documentExpiredOn(
                                  DateFormat.yMMMd(locale).format(until),
                                )
                              : l10n.documentValidUntil(
                                  DateFormat.yMMMd(locale).format(until),
                                ),
                          style: muted,
                        ),
                    ],
                  ),
                ),
                // Sin cerrar se lee igual; que se vea que aún no lo está.
                if (!document.sealed) ...[
                  const SizedBox(width: 12),
                  StatusTag(l10n.documentUnsealed, tone: StatusTone.neutral),
                ],
                // De qué cita es: allí está con lo demás de ese día.
                if (document.appointmentId case final appointmentId?) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => onOpenVisit(appointmentId),
                    child: Text(l10n.visitGoTo),
                  ),
                ],
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => onOpen(document),
                  child: Text(l10n.documentOpen),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
