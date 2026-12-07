import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/client_question.dart';

/// Una pregunta de un cuestionario con su forma de responderla: sí o no, una opción de una
/// lista o texto libre.
class QuestionField extends StatelessWidget {
  const QuestionField({
    required this.question,
    required this.answer,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  final ClientQuestion question;

  /// Lo que hay respondido; `null` si nada.
  final String? answer;

  /// La respuesta cambia; `null` si se deja sin responder.
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = Text(
      // El asterisco de las obligatorias no se queda solo en otra línea.
      question.mandatory ? '${question.text} *' : question.text,
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(fontSize: 18, height: 1.4, color: AppColors.ink),
    );
    return switch (question.kind) {
      QuestionKind.yesNo => LayoutBuilder(
        builder: (context, constraints) {
          final yes = OptionButton(
            label: l10n.clientYes,
            selected: answer == ClientQuestion.yes,
            onTap: enabled ? () => onChanged(ClientQuestion.yes) : null,
          );
          final no = OptionButton(
            label: l10n.clientNo,
            selected: answer == ClientQuestion.no,
            onTap: enabled ? () => onChanged(ClientQuestion.no) : null,
          );
          // En una columna estrecha, las respuestas van debajo de la pregunta.
          if (constraints.maxWidth < 460) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label,
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: yes),
                    const SizedBox(width: 10),
                    Expanded(child: no),
                  ],
                ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: label),
              const SizedBox(width: 20),
              SizedBox(width: 92, child: yes),
              const SizedBox(width: 8),
              SizedBox(width: 92, child: no),
            ],
          );
        },
      ),
      QuestionKind.choice => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label,
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in question.options)
                OptionButton(
                  label: option,
                  selected: answer == option,
                  pill: true,
                  onTap: enabled ? () => onChanged(option) : null,
                ),
            ],
          ),
        ],
      ),
      QuestionKind.text => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label,
          const SizedBox(height: 8),
          TextFormField(
            initialValue: answer,
            enabled: enabled,
            maxLength: 500,
            decoration: const InputDecoration(counterText: ''),
            onChanged: (value) =>
                onChanged(value.trim().isEmpty ? null : value.trim()),
          ),
        ],
      ),
    };
  }
}
