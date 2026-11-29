import 'package:material_ui/material_ui.dart';

import '../../templates/template_content.dart';
import '../app_colors.dart';
import '../widgets/option_button.dart';
import 'questions_editor.dart';
import 'template_words.dart';

final _token = RegExp(r'\{\{([\w.]+)\}\}');

/// Un texto como lo verá quien lo lea, con el nombre de cada campo en el sitio de sus
/// llaves, resaltado.
TextSpan templatePreview(TemplateWords words, String body, TextStyle? style) {
  final byKey = {for (final field in TemplateField.values) field.key: field};
  final spans = <InlineSpan>[];
  var from = 0;
  for (final match in _token.allMatches(body)) {
    final field = byKey[match.group(1)];
    if (field == null) {
      continue;
    }
    spans
      ..add(TextSpan(text: body.substring(from, match.start)))
      ..add(
        TextSpan(
          text: words.fieldName(field),
          style: const TextStyle(
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    from = match.end;
  }
  spans.add(TextSpan(text: body.substring(from)));
  return TextSpan(style: style, children: spans);
}

/// Lo que dice un documento, para escribirlo. Un cuestionario lleva una introducción y sus
/// preguntas; lo demás, un texto, con los campos que se rellenan solos a mano para
/// ponerlos donde está el cursor.
class TemplateContentEditor extends StatelessWidget {
  const TemplateContentEditor({
    required this.words,
    required this.kind,
    required this.body,
    required this.questions,
    required this.onQuestionsChanged,
    required this.enabled,
    this.questionsKey,
    super.key,
  });

  final TemplateWords words;
  final TemplateKind kind;
  final TextEditingController body;
  final List<TemplateQuestion> questions;
  final ValueChanged<List<TemplateQuestion>> onQuestionsChanged;

  /// Si no, las preguntas no se pueden cambiar: se está guardando.
  final bool enabled;

  /// Cambia cuando las preguntas se sustituyen enteras, para que su editor empiece de
  /// cero.
  final Key? questionsKey;

  /// Pone un campo donde está el cursor, o al final si el texto no lo tiene.
  void _insert(TemplateField field) {
    final value = body.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    body.value = TextEditingValue(
      text: value.text.replaceRange(start, end, field.token),
      selection: TextSelection.collapsed(offset: start + field.token.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: body,
          minLines: kind.questionnaire ? 2 : 8,
          maxLines: null,
          maxLength: 50000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: kind.questionnaire ? words.introLabel : words.bodyLabel,
            alignLabelWithHint: true,
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        if (kind.questionnaire)
          QuestionsEditor(
            key: questionsKey,
            words: words,
            questions: questions,
            enabled: enabled,
            onChanged: onQuestionsChanged,
          )
        else ...[
          Text(
            words.fieldsHint,
            style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final field in kind.fields)
                OptionButton(
                  label: words.fieldName(field),
                  selected: false,
                  pill: true,
                  onTap: () => _insert(field),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
