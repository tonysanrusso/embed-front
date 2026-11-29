import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/client_question.dart';

/// Una pregunta con lo que la clienta respondió, para repasarlo: lo que contó la última
/// vez, o lo que está a punto de firmar.
class AnswerLine extends StatelessWidget {
  const AnswerLine({required this.question, required this.answer, super.key});

  final ClientQuestion question;

  /// La respuesta tal como se guarda.
  final String answer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(question.text, style: text.bodyLarge)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              // Las de sí o no se guardan con un código; las demás, como se leen.
              question.kind != QuestionKind.yesNo
                  ? answer
                  : answer == ClientQuestion.yes
                  ? l10n.clientYes
                  : l10n.clientNo,
              textAlign: TextAlign.end,
              style: text.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
