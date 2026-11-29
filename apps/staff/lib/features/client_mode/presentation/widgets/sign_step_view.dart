import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/client_step.dart';
import '../../domain/model/consent_document.dart';
import '../../domain/model/questionnaire_answers.dart';
import 'answer_line.dart';
import 'client_buttons.dart';
import 'client_greeting.dart';
import 'client_reader.dart';
import 'document_card.dart';
import 'signature_fields.dart';
import 'signature_pad.dart';

/// Lo último que hace la clienta: ve la lista de lo que firma, abre lo que quiera leer
/// entero y firma una sola vez. Si es menor de edad firma también quien la acompaña.
class SignStepView extends StatefulWidget {
  const SignStepView({
    required this.step,
    required this.questionnaire,
    required this.answers,
    required this.greeting,
    required this.signerName,
    required this.guardianName,
    required this.revisable,
    required this.busy,
    required this.onSign,
    required this.onRevise,
    super.key,
  });

  final SignStep step;

  /// El cuestionario que ha rellenado y lo que ha respondido; `null` si no lo firma.
  final QuestionnaireStep? questionnaire;
  final QuestionnaireAnswers? answers;

  /// Cómo se la saluda si es lo primero que ve; `null` si ya se la ha saludado.
  final String? greeting;

  /// El nombre completo de la clienta, que es quien firma.
  final String signerName;

  /// El nombre de quien la acompaña; `null` si la clienta es mayor de edad.
  final String? guardianName;

  /// Aún puede volver al cuestionario a cambiar una respuesta: no está guardado.
  final bool revisable;

  /// Se están guardando las firmas.
  final bool busy;

  /// Han firmado: la imagen PNG de la firma de la clienta y, si es menor, la de quien la
  /// acompaña.
  final void Function(Uint8List signature, Uint8List? guardianSignature) onSign;

  /// Quiere cambiar alguna respuesta del cuestionario antes de firmar.
  final VoidCallback onRevise;

  @override
  State<SignStepView> createState() => _SignStepViewState();
}

class _SignStepViewState extends State<SignStepView> {
  final _signature = SignatureController();

  /// El recuadro de quien acompaña a una menor; `null` si la clienta es mayor de edad.
  late final SignatureController? _guardian = widget.guardianName == null
      ? null
      : SignatureController();

  /// Los consentimientos, como se le enseñan: los de un mismo documento, juntos.
  late final List<ConsentGroup> _groups = ConsentGroup.of(widget.step.consents);

  /// Lee sus respuestas al cuestionario.
  bool _readingAnswers = false;

  /// El consentimiento que lee entero; `null` si ninguno.
  ConsentGroup? _readingConsent;

  @override
  void initState() {
    super.initState();
    _signature.addListener(_onSigned);
    _guardian?.addListener(_onSigned);
  }

  @override
  void dispose() {
    _signature
      ..removeListener(_onSigned)
      ..dispose();
    _guardian
      ?..removeListener(_onSigned)
      ..dispose();
    super.dispose();
  }

  /// Los botones se encienden con el primer trazo.
  void _onSigned() => setState(() {});

  Future<void> _sign() async =>
      widget.onSign(await _signature.toPng(), await _guardian?.toPng());

  void _clear() {
    _signature.clear();
    _guardian?.clear();
  }

  void _closeReader() => setState(() {
    _readingAnswers = false;
    _readingConsent = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final questionnaire = widget.questionnaire;
    final answers = widget.answers;
    final signsAnswers =
        widget.step.questionnaire && questionnaire != null && answers != null;

    if (_readingAnswers && signsAnswers) {
      return ClientReader(
        title: l10n.clientSignQuestionnaire,
        onClose: _closeReader,
        action: widget.revisable ? l10n.clientSignRevise : null,
        onAction: widget.busy ? null : widget.onRevise,
        child: _Answers(questionnaire: questionnaire, answers: answers),
      );
    }
    if (_readingConsent case final consent?) {
      return ClientReader(
        title: consent.title,
        onClose: _closeReader,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, document) in consent.documents.indexed) ...[
              if (index > 0) const SizedBox(height: 28),
              Text(document.serviceName.toUpperCase(), style: text.labelSmall),
              const SizedBox(height: 10),
              DocumentText(document.text),
            ],
          ],
        ),
      );
    }

    final guardian = _guardian;
    final started = !_signature.isEmpty || !(guardian?.isEmpty ?? true);
    final signed = !_signature.isEmpty && !(guardian?.isEmpty ?? false);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClientGreeting(
                greeting: widget.greeting,
                lead: l10n.clientSignTitle,
              ),
              const SizedBox(height: 12),
              Text(
                guardian == null
                    ? l10n.clientSignLead
                    : l10n.clientSignLeadBoth,
                style: text.bodyLarge?.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: Material(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.all(Radius.circular(24)),
                  clipBehavior: Clip.antiAlias,
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      if (signsAnswers)
                        _SignedItem(
                          title: l10n.clientSignQuestionnaire,
                          detail: l10n.clientSignAnswers(answers.count),
                          action: l10n.clientSignView,
                          onOpen: () => setState(() => _readingAnswers = true),
                        ),
                      for (final group in _groups)
                        _SignedItem(
                          title: group.title,
                          detail: group.documents
                              .map((document) => document.serviceName)
                              .join(', '),
                          action: l10n.clientSignRead,
                          onOpen: () => setState(() => _readingConsent = group),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 32),
        SizedBox(
          width: 440,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SignatureFields(
                client: _signature,
                guardian: guardian,
                clientName: widget.signerName.split(' ').first,
                guardianName: widget.guardianName,
                height: 240,
                enabled: !widget.busy,
              ),
              if (guardian == null) ...[
                const SizedBox(height: 12),
                Text(widget.signerName, style: text.bodyMedium),
              ],
              // Lo que respondió lo declara cierto: se dice junto a la firma.
              if (signsAnswers) ...[
                const SizedBox(height: 8),
                Text(
                  guardian == null
                      ? l10n.clientSignatureTruth
                      : l10n.clientSignatureTruthBoth,
                  style: text.bodyMedium,
                ),
              ],
              const Spacer(),
              FilledButton(
                onPressed: widget.busy || !signed ? null : _sign,
                style: ClientButtons.primary,
                child: Text(l10n.clientSignFinish, style: ClientButtons.label),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: widget.busy || !started ? null : _clear,
                style: ClientButtons.secondary,
                child: Text(
                  l10n.clientSignatureClear,
                  style: ClientButtons.secondaryLabel,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Algo de lo que firma, en la lista: qué es y cómo abrirlo. Se abre tocando donde sea.
class _SignedItem extends StatelessWidget {
  const _SignedItem({
    required this.title,
    required this.detail,
    required this.action,
    required this.onOpen,
  });

  final String title;
  final String detail;

  /// «Ver» o «Leer», ya escrito.
  final String action;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.bodyLarge?.copyWith(
                        fontSize: 19,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(detail, style: text.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                action,
                style: text.bodyLarge?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lo que ha respondido en el cuestionario, para repasarlo antes de firmar: las del
/// cuestionario general y, debajo, las de cada tratamiento de hoy.
class _Answers extends StatelessWidget {
  const _Answers({required this.questionnaire, required this.answers});

  final QuestionnaireStep questionnaire;
  final QuestionnaireAnswers answers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final question in questionnaire.questions)
          if (answers.general[question.id] case final answer?)
            AnswerLine(question: question, answer: answer),
        for (final treatment in questionnaire.treatments)
          if (answers.treatments[treatment.lineId] case final given?
              when given.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              l10n.clientTreatmentLabel(treatment.serviceName.toUpperCase()),
              style: text.labelSmall,
            ),
            const SizedBox(height: 10),
            for (final question in treatment.questions)
              if (given[question.id] case final answer?)
                AnswerLine(question: question, answer: answer),
          ],
      ],
    );
  }
}
