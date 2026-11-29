import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/client_question.dart';
import '../../domain/model/client_step.dart';
import '../../domain/model/questionnaire_answers.dart';
import '../../domain/model/treatment_questions.dart';
import 'answer_line.dart';
import 'client_buttons.dart';
import 'client_greeting.dart';
import 'question_field.dart';

/// El cuestionario de salud. Quien tiene uno vigente ve lo que respondió y confirma que
/// nada ha cambiado; quien no, o quien quiere cambiar algo, lo rellena entero. En los dos
/// casos responde además las preguntas de sus tratamientos de hoy.
///
/// Aquí no se firma: el cuestionario relleno entero se firma al final, con lo demás.
class QuestionnaireStepView extends StatefulWidget {
  const QuestionnaireStepView({
    required this.step,
    required this.greeting,
    required this.filling,
    required this.initial,
    required this.busy,
    required this.onConfirm,
    required this.onRefill,
    required this.onKeep,
    super.key,
  });

  final QuestionnaireStep step;

  /// Cómo se la saluda si es lo primero que ve; `null` si ya se la ha saludado.
  final String? greeting;

  /// Lo está rellenando entero, en vez de confirmar que nada ha cambiado.
  final bool filling;

  /// Lo que ya había respondido, si vuelve desde la firma para cambiar algo; `null` la
  /// primera vez.
  final QuestionnaireAnswers? initial;

  /// Se está guardando lo que ha respondido.
  final bool busy;

  /// Nada ha cambiado: solo van las respuestas de sus tratamientos, por servicio.
  final ValueChanged<Map<String, Map<String, String>>> onConfirm;

  /// Algo ha cambiado: quiere rellenarlo de nuevo.
  final VoidCallback onRefill;

  /// Lo ha rellenado entero: sus respuestas, que firmará al final.
  final ValueChanged<QuestionnaireAnswers> onKeep;

  @override
  State<QuestionnaireStepView> createState() => _QuestionnaireStepViewState();
}

class _QuestionnaireStepViewState extends State<QuestionnaireStepView> {
  final _scroll = ScrollController();

  /// Sus respuestas al cuestionario general. Empieza con lo que ya había respondido hoy
  /// o, si no, con lo que respondió la última vez.
  late final Map<String, String> _answers = switch (widget.initial) {
    final initial? => Map.of(initial.general),
    null => _previous(),
  };

  /// Sus respuestas a las preguntas de cada tratamiento, por servicio de la cita.
  late final Map<String, Map<String, String>> _treatments = {
    for (final MapEntry(key: lineId, value: answers)
        in (widget.initial?.treatments ?? const {}).entries)
      lineId: Map.of(answers),
  };

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Lo que respondió la última vez, solo donde sigue valiendo: el centro puede haber
  /// cambiado las preguntas o sus opciones desde entonces.
  Map<String, String> _previous() {
    final previous = widget.step.previousAnswers;
    return {
      for (final question in widget.step.questions)
        if (previous[question.id] case final answer?)
          if (switch (question.kind) {
            QuestionKind.yesNo =>
              answer == ClientQuestion.yes || answer == ClientQuestion.no,
            QuestionKind.choice => question.options.contains(answer),
            QuestionKind.text => answer.trim().isNotEmpty,
          })
            question.id: answer,
    };
  }

  void _answer(String id, String? value) => setState(() {
    value == null ? _answers.remove(id) : _answers[id] = value;
  });

  void _answerTreatment(String lineId, String id, String? value) =>
      setState(() {
        final answers = _treatments.putIfAbsent(lineId, () => {});
        value == null ? answers.remove(id) : answers[id] = value;
      });

  /// Las respuestas de los tratamientos tal como se envían: una entrada por servicio que
  /// tiene preguntas, aunque no haya respondido ninguna opcional.
  Map<String, Map<String, String>> _sent() => {
    for (final treatment in widget.step.treatments)
      treatment.lineId: Map.of(_treatments[treatment.lineId] ?? const {}),
  };

  @override
  Widget build(BuildContext context) =>
      widget.filling ? _form(context) : _confirmation(context);

  /// «¿Ha cambiado algo?»: lo que contó, y las preguntas de hoy a un lado.
  Widget _confirmation(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final step = widget.step;
    final ready = !widget.busy && step.treatmentsAnswered(_treatments);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          // Sin tratamientos con preguntas la columna ocupa toda la pantalla: los botones
          // no se estiran con ella.
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClientGreeting(
                    greeting: widget.greeting,
                    lead: l10n.clientConfirmTitle,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.clientConfirmBody,
                    style: text.bodyLarge?.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (final question in step.questions)
                            if (_answers[question.id] case final answer?)
                              AnswerLine(question: question, answer: answer),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Un botón apagado sin explicación desconcierta: se dice qué falta.
                  if (!step.treatmentsAnswered(_treatments)) ...[
                    Text(l10n.clientMissingAnswers, style: text.bodyMedium),
                    const SizedBox(height: 8),
                  ],
                  FilledButton(
                    onPressed: ready ? () => widget.onConfirm(_sent()) : null,
                    style: ClientButtons.primary,
                    child: Text(
                      l10n.clientConfirmSame,
                      style: ClientButtons.label,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: widget.busy ? null : widget.onRefill,
                    style: ClientButtons.secondary,
                    child: Text(
                      l10n.clientConfirmChange,
                      style: ClientButtons.secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (step.treatments.isNotEmpty) ...[
          const SizedBox(width: 56),
          SizedBox(
            width: 440,
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _treatmentFields(l10n, text),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// El cuestionario entero, con lo que contó la última vez ya puesto.
  Widget _form(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final step = widget.step;
    final introduction = step.introduction;
    final complete =
        step.answered(_answers) && step.treatmentsAnswered(_treatments);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 360,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClientGreeting(
                greeting: widget.greeting,
                lead: l10n.clientQuestionnaireLead,
              ),
              const SizedBox(height: 12),
              Text(
                step.previousAnswers.isEmpty
                    ? l10n.clientQuestionnaireHint
                    : l10n.clientQuestionnairePrefilled,
                style: text.bodyLarge?.copyWith(fontSize: 17),
              ),
              const Spacer(),
              // Un botón apagado sin explicación desconcierta: se dice qué falta.
              if (!complete) ...[
                Text(l10n.clientMissingAnswers, style: text.bodyMedium),
                const SizedBox(height: 8),
              ],
              FilledButton(
                onPressed: widget.busy || !complete
                    ? null
                    : () => widget.onKeep(
                        QuestionnaireAnswers(
                          general: Map.of(_answers),
                          treatments: _sent(),
                        ),
                      ),
                style: ClientButtons.primary,
                child: Text(l10n.clientContinue, style: ClientButtons.label),
              ),
            ],
          ),
        ),
        const SizedBox(width: 48),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(32, 28, 16, 28),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.all(Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.stepHealthQuestionnaire,
                  style: text.headlineMedium?.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Scrollbar(
                    controller: _scroll,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: const EdgeInsets.only(right: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (introduction != null) ...[
                            Text(introduction, style: text.bodyLarge),
                            const SizedBox(height: 20),
                          ],
                          for (final question in step.questions) ...[
                            QuestionField(
                              key: ValueKey(question.id),
                              question: question,
                              answer: _answers[question.id],
                              enabled: !widget.busy,
                              onChanged: (value) => _answer(question.id, value),
                            ),
                            const SizedBox(height: 20),
                          ],
                          ..._treatmentFields(l10n, text),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Las preguntas de cada tratamiento de hoy, bajo el nombre de su servicio.
  List<Widget> _treatmentFields(AppLocalizations l10n, TextTheme text) => [
    for (final TreatmentQuestions treatment in widget.step.treatments) ...[
      Text(
        l10n.clientTreatmentLabel(treatment.serviceName.toUpperCase()),
        style: text.labelSmall,
      ),
      const SizedBox(height: 14),
      for (final question in treatment.questions) ...[
        QuestionField(
          key: ValueKey('${treatment.lineId}/${question.id}'),
          question: question,
          answer: _treatments[treatment.lineId]?[question.id],
          enabled: !widget.busy,
          onChanged: (value) =>
              _answerTreatment(treatment.lineId, question.id, value),
        ),
        const SizedBox(height: 20),
      ],
    ],
  ];
}
