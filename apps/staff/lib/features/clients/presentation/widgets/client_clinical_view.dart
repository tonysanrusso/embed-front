import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/clinical_record.dart';
import 'clinical_editors.dart';
import 'record_block.dart';

/// La ficha clínica de una clienta: sus alertas, su cuestionario de salud, las notas de
/// sus sesiones, lo que ha firmado y sus pruebas de alergia. Las alertas y las pruebas de
/// alergia se anotan aquí mismo. Solo la abre quien tiene permiso clínico.
class ClientClinicalView extends ConsumerWidget {
  const ClientClinicalView({required this.clientId, super.key});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final record = ref.watch(clinicalRecordProvider(clientId));
    final loaded = record.value;
    // Son pocos bloques: se pintan todos, y así lo que se anota abajo no se pierde al
    // desplazarse.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RecordBlock(
            title: l10n.clinicalAlerts,
            value: record,
            builder: (record) =>
                AlertsEditor(clientId: clientId, alerts: record.alerts),
          ),
          const SizedBox(height: 14),
          RecordBlock(
            title: l10n.clinicalQuestionnaire,
            value: record,
            trailing: loaded == null ? null : _State(record: loaded),
            builder: (record) => _Answers(answers: record.answers),
          ),
          const SizedBox(height: 14),
          RecordBlock(
            title: l10n.clinicalNotes,
            value: record,
            builder: (record) => _Notes(notes: record.notes, locale: locale),
          ),
          const SizedBox(height: 14),
          RecordBlock(
            title: l10n.clinicalAllergies,
            value: record,
            builder: (record) => AllergyTestsEditor(
              clientId: clientId,
              tests: record.allergyTests,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cómo está su cuestionario: vigente y hasta cuándo, caducado o sin rellenar.
class _State extends StatelessWidget {
  const _State({required this.record});

  final ClinicalRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final validUntil = record.questionnaireValidUntil;
    final (label, tone) = switch (record.questionnaire) {
      QuestionnaireState.valid => (
        validUntil == null
            ? l10n.questionnaireValid
            : l10n.questionnaireValidUntil(
                DateFormat.yMMMd(locale).format(validUntil),
              ),
        StatusTone.positive,
      ),
      QuestionnaireState.expired => (
        l10n.questionnaireExpired,
        StatusTone.attention,
      ),
      QuestionnaireState.missing => (
        l10n.questionnaireMissing,
        StatusTone.neutral,
      ),
    };
    return StatusTag(label, tone: tone);
  }
}

/// Lo que respondió, con lo que avisa a quien la atiende destacado.
class _Answers extends StatelessWidget {
  const _Answers({required this.answers});

  final List<HealthAnswer> answers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    if (answers.isEmpty) {
      return Text(
        l10n.clinicalNoAnswers,
        style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
      );
    }
    return Column(
      children: [
        for (final answer in answers)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    answer.question,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Text(
                    answer.answer,
                    textAlign: TextAlign.end,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: answer.alert ? AppColors.warning : AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Las notas de sus sesiones, de la más reciente a la más antigua.
class _Notes extends StatelessWidget {
  const _Notes({required this.notes, required this.locale});

  final List<SessionNoteEntry> notes;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    if (notes.isEmpty) {
      return Text(
        l10n.clinicalNoNotes,
        style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final note in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        [
                          if (note.writtenAt case final written?)
                            DateFormat.yMMMd(locale).format(written),
                          ?note.serviceName,
                        ].join(' · '),
                        style: text.titleMedium?.copyWith(color: AppColors.ink),
                      ),
                    ),
                    if (!note.complete) ...[
                      const SizedBox(width: 10),
                      StatusTag(
                        l10n.noteUnfinished,
                        tone: StatusTone.attention,
                      ),
                    ],
                  ],
                ),
                if (note.values.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    note.values
                        .map((value) => '${value.label}: ${value.value}')
                        .join(' · '),
                    style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                  ),
                ],
                if (note.observations case final observations?
                    when observations.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    observations,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
