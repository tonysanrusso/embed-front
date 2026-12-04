import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../domain/model/clinical_record.dart';

/// Unas respuestas, cada una con su pregunta: lo que avisa a quien la atiende, destacado.
class HealthAnswersList extends StatelessWidget {
  const HealthAnswersList({required this.answers, super.key});

  final List<HealthAnswer> answers;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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

/// Lo apuntado en la nota de una sesión: sus campos y sus observaciones.
class SessionNoteBody extends StatelessWidget {
  const SessionNoteBody({required this.note, super.key});

  final SessionNoteEntry note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final soft = text.bodyMedium?.copyWith(color: AppColors.inkSoft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (note.values.isNotEmpty)
          Text(
            note.values
                .map((value) => '${value.label}: ${value.value}')
                .join(' · '),
            style: soft,
          ),
        if (note.observations case final observations?
            when observations.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: note.values.isEmpty ? 0 : 2),
            child: Text(observations, style: soft),
          ),
      ],
    );
  }
}
