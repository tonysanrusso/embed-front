import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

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
    super.key,
  });

  final String clientId;

  /// Abre ese documento firmado a pantalla completa.
  final ValueChanged<SignedDocument> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: RecordBlock(
        title: l10n.clinicalDocuments,
        value: ref.watch(signedDocumentsProvider(clientId)),
        builder: (documents) =>
            _Documents(documents: documents, onOpen: onOpen),
      ),
    );
  }
}

class _Documents extends StatelessWidget {
  const _Documents({required this.documents, required this.onOpen});

  final List<SignedDocument> documents;
  final ValueChanged<SignedDocument> onOpen;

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
                          document.onPaper
                              ? l10n.documentOnPaper
                              : l10n.documentOnTablet,
                          if (document.guardianName case final guardian?)
                            l10n.documentWithGuardian(guardian),
                        ].join(' · '),
                        style: muted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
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
