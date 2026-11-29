import 'package:material_ui/material_ui.dart';

import '../../templates/template_content.dart';
import '../app_colors.dart';
import '../widgets/list_editor_parts.dart';
import '../widgets/option_button.dart';
import 'template_words.dart';

/// Las preguntas de un cuestionario, para cambiarlas: cada una se resume en una línea y se
/// abre para decir qué pregunta, cómo se responde, si es obligatoria y con qué respuestas
/// avisa en la ficha. Se ordenan con las flechas.
class QuestionsEditor extends StatefulWidget {
  const QuestionsEditor({
    required this.words,
    required this.questions,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  final TemplateWords words;
  final List<TemplateQuestion> questions;
  final ValueChanged<List<TemplateQuestion>> onChanged;
  final bool enabled;

  @override
  State<QuestionsEditor> createState() => _QuestionsEditorState();
}

class _QuestionsEditorState extends State<QuestionsEditor> {
  /// El servidor no admite más en un cuestionario, ni más opciones en una pregunta.
  static const _maxQuestions = 100;
  static const _maxOptions = 30;

  /// La que está abierta.
  String? _openId;

  /// Cambia cuando las opciones de la abierta dejan de ser las mismas casillas.
  int _revision = 0;

  /// Un identificador que ninguna pregunta ha tenido: con él se guardan las respuestas, y
  /// las de una pregunta quitada no deben pasar a otra.
  String _newId() {
    var id = 'q${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
    while (widget.questions.any((question) => question.id == id)) {
      id = '${id}x';
    }
    return id;
  }

  void _replace(int index, TemplateQuestion question) => widget.onChanged([
    for (var i = 0; i < widget.questions.length; i++)
      if (i == index) question else widget.questions[i],
  ]);

  void _move(int index, int by) {
    final moved = [...widget.questions];
    final question = moved.removeAt(index);
    moved.insert(index + by, question);
    widget.onChanged(moved);
  }

  void _add() {
    final question = TemplateQuestion.fresh(_newId());
    setState(() => _openId = question.id);
    widget.onChanged([...widget.questions, question]);
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.words;
    final text = Theme.of(context).textTheme;
    final questions = widget.questions;
    final enabled = widget.enabled;

    Widget closed(int index, TemplateQuestion question) => OrderedRow(
      words: words.list,
      onUp: enabled && index > 0 ? () => _move(index, -1) : null,
      onDown: enabled && index < questions.length - 1
          ? () => _move(index, 1)
          : null,
      onOpen: enabled
          ? () => setState(() {
              _openId = question.id;
              _revision++;
            })
          : null,
      onRemove: enabled
          ? () => widget.onChanged([
              for (final other in questions)
                if (other.id != question.id) other,
            ])
          : null,
      child: QuestionLine(words: words, number: index + 1, question: question),
    );

    Widget open(int index, TemplateQuestion question) => OpenEntry(
      words: words.list,
      onDone: () => setState(() => _openId = null),
      children: [
        InlineField(
          key: ValueKey('${question.id}-text'),
          initial: question.text,
          label: words.questionLabel(index + 1),
          maxLength: 500,
          enabled: enabled,
          onChanged: (value) => _replace(index, question.withText(value)),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in AnswerKind.values)
              OptionButton(
                label: words.answerKindName(kind),
                selected: question.kind == kind,
                pill: true,
                onTap: enabled
                    ? () {
                        setState(() => _revision++);
                        _replace(index, question.withKind(kind));
                      }
                    : null,
              ),
          ],
        ),
        if (question.kind == AnswerKind.choice)
          OptionsEditor(
            words: words.list,
            keyPrefix: '${question.id}-$_revision',
            options: question.options,
            // Con menos de dos no sería de elegir.
            min: 2,
            max: _maxOptions,
            enabled: enabled,
            onChanged: (i, value) =>
                _replace(index, question.withOption(i, value)),
            onRemoved: (i) {
              setState(() => _revision++);
              _replace(index, question.withoutOption(i));
            },
            onAdded: () => _replace(index, question.withNewOption()),
          ),
        CheckboxListTile(
          value: question.required,
          onChanged: enabled
              ? (value) => _replace(
                  index,
                  question.withRequired(required: value ?? false),
                )
              : null,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(words.questionRequired, style: text.bodyLarge),
        ),
        if (question.answers.isNotEmpty) ...[
          Text(
            words.alertHint,
            style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final answer in question.answers)
                OptionButton(
                  label: words.answerName(answer),
                  selected: question.alertOn.contains(answer),
                  pill: true,
                  onTap: enabled
                      ? () => _replace(index, question.toggleAlert(answer))
                      : null,
                ),
            ],
          ),
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < questions.length; i++) ...[
          const Divider(height: 1, color: AppColors.line),
          KeyedSubtree(
            key: ValueKey(questions[i].id),
            child: questions[i].id == _openId
                ? open(i, questions[i])
                : closed(i, questions[i]),
          ),
        ],
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            onPressed: enabled && questions.length < _maxQuestions
                ? _add
                : null,
            child: Text(words.addQuestion),
          ),
        ),
      ],
    );
  }
}

/// Una pregunta en dos líneas: lo que pregunta y cómo se responde, o lo que le falta.
class QuestionLine extends StatelessWidget {
  const QuestionLine({
    required this.words,
    required this.number,
    required this.question,
    super.key,
  });

  final TemplateWords words;
  final int number;
  final TemplateQuestion question;

  @override
  Widget build(BuildContext context) {
    final written = question.text.trim();
    return EntryLine(
      title: '$number. ${written.isEmpty ? words.unwritten : written}',
      summary: words.questionSummary(question),
      flawed: question.flaw != null,
    );
  }
}
