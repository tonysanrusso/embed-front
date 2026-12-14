import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/option_tone.dart';
import 'package:embed_shared/ui/templates/questions_editor.dart';
import 'package:embed_shared/ui/templates/template_content_editor.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/documents_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/center_templates.dart';
import '../../domain/model/settings_failure.dart';
import 'consent_validity_card.dart';
import 'document_text.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// Lo último que ha salido bien, para decirlo.
enum _Done { draftSaved, published, adopted, saved }

/// La ficha de un documento: la versión en uso, el borrador en el que se trabaja y que se
/// publica, y su nombre y si se usa. Un cuestionario lleva preguntas donde los demás
/// llevan un texto. Sin [template] es uno en blanco que aún no se ha
/// guardado.
///
/// Uno que nunca se ha publicado no lo ha visto nadie: se descarta y desaparece. Uno
/// publicado solo se deja de usar, porque lo firmado o respondido con él se conserva.
class DocumentForm extends ConsumerStatefulWidget {
  const DocumentForm({
    required this.kind,
    required this.template,
    required this.onCreated,
    required this.onDiscarded,
    super.key,
  });

  final TemplateKind kind;
  final CenterTemplate? template;

  /// Uno en blanco se acaba de guardar por primera vez, con ese identificador.
  final ValueChanged<String> onCreated;

  /// Se ha descartado: ya no existe, y no queda ficha que ver.
  final VoidCallback onDiscarded;

  @override
  ConsumerState<DocumentForm> createState() => _DocumentFormState();
}

class _DocumentFormState extends ConsumerState<DocumentForm> {
  late final _body = TextEditingController(
    text: widget.template?.editable.body,
  );
  late final _name = TextEditingController(text: widget.template?.name);

  late List<TemplateQuestion> _questions =
      widget.template?.editable.questions ?? const [];

  /// Cambia cuando las preguntas se sustituyen enteras, para que su editor empiece de
  /// cero.
  int _resets = 0;

  /// Lo tiene desde que se guarda por primera vez.
  late String? _id = widget.template?.id;

  /// Quien publica confirma que el texto está validado.
  bool _validated = false;

  /// Se ha pedido descartarlo y falta confirmarlo.
  bool _discarding = false;

  /// Se está preguntando si de verdad se tiran los cambios guardados sin publicar.
  bool _discardingDraft = false;
  bool _busy = false;
  SettingsFailure? _failure;
  _Done? _done;

  @override
  void initState() {
    super.initState();
    _body.addListener(_typed);
    _name.addListener(_typed);
  }

  @override
  void dispose() {
    _body.dispose();
    _name.dispose();
    super.dispose();
  }

  // Lo que se dijo de lo anterior ya no vale para lo que se está escribiendo.
  void _typed() => setState(() => _done = null);

  /// Lo que se está viendo, tal como se guardaría.
  TemplateContent get _content => TemplateContent(
    body: _body.text.trim(),
    questions: [for (final question in _questions) question.clean],
  );

  /// Pone en la ficha otro contenido: el que se trae de la biblioteca o el que había.
  void _show(TemplateContent content) {
    _body.text = content.body;
    setState(() {
      _questions = content.questions;
      _resets++;
    });
  }

  Future<void> _run(_Done done, Future<void> Function() change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await change();
      // Hasta que no se ve cómo ha quedado no se deja seguir.
      await ref.read(centerTemplatesProvider.future);
      _done = done;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  /// Tira los cambios guardados de un texto ya publicado y vuelve a enseñar lo que está
  /// en uso.
  Future<void> _discardDraft(CenterTemplate template) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(documentsEditorProvider).discardDraft(template);
      await ref.read(centerTemplatesProvider.future);
      final inUse = template.current;
      if (mounted && inUse != null) {
        _show(inUse.content);
      }
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _discardingDraft = false;
        _done = null;
      });
    }
  }

  Future<void> _discard(CenterTemplate template) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(documentsEditorProvider).discard(template);
      await ref.read(centerTemplatesProvider.future);
      if (mounted) {
        widget.onDiscarded();
      }
      return;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _discarding = false;
      });
    }
  }

  Future<void> _saveDraft(String ownName) => _run(_Done.draftSaved, () async {
    final editor = ref.read(documentsEditorProvider);
    final id = _id;
    if (id != null) {
      await editor.saveDraft(id, _content);
      return;
    }
    final created = await editor.create(widget.kind, ownName, _content);
    _id = created;
    widget.onCreated(created);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final words = templateWords(l10n);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final editor = ref.read(documentsEditorProvider);
    final template = widget.template;
    final current = template?.current;
    final kind = widget.kind;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final failure = _failure;

    // Uno de los que el centro tiene uno solo se llama como su clase.
    final ownName = kind.single
        ? templateKindName(l10n, kind)
        : _name.text.trim();
    final fresh = _id == null;
    // Recién guardado por primera vez, aún no ha llegado cómo ha quedado.
    final waiting = _busy || (!fresh && template == null);
    final content = _content;
    final valid = content.validFor(kind);
    final dirty = content != (template?.editable ?? const TemplateContent());
    final canSave =
        !waiting && valid && dirty && (!fresh || ownName.isNotEmpty);
    final canPublish =
        !waiting &&
        template != null &&
        _validated &&
        valid &&
        content != current?.content;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (template != null && template.libraryUpdate) ...[
          Material(
            color: AppColors.accentSoft,
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.documentLibraryUpdate,
                      style: text.bodyMedium?.copyWith(color: AppColors.ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: waiting
                        ? null
                        : () => _run(_Done.adopted, () async {
                            _show(await editor.adoptLibraryUpdate(template.id));
                          }),
                    child: Text(l10n.documentAdopt),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (current != null) ...[
          SettingsFrame(
            title: l10n.documentCurrentCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(templateVersionLine(l10n, locale, current), style: muted),
                const SizedBox(height: 10),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: kind.questionnaire
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (current.content.body.isNotEmpty) ...[
                                Text(current.content.body, style: muted),
                                const SizedBox(height: 10),
                              ],
                              for (final (index, question)
                                  in current.content.questions.indexed)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: QuestionLine(
                                    words: words,
                                    number: index + 1,
                                    question: question,
                                  ),
                                ),
                            ],
                          )
                        : Text.rich(
                            templatePreview(
                              words,
                              current.content.body,
                              text.bodyMedium?.copyWith(
                                color: AppColors.graphiteRaised,
                                height: 1.55,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        SettingsFrame(
          title: l10n.documentDraftCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                kind.questionnaire
                    ? l10n.documentDraftHintQuestions
                    : l10n.documentDraftHint,
                style: muted,
              ),
              const SizedBox(height: 12),
              if (fresh && !kind.single) ...[
                TextField(
                  controller: _name,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.documentName,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TemplateContentEditor(
                words: words,
                kind: kind,
                body: _body,
                questions: _questions,
                questionsKey: ValueKey(_resets),
                enabled: !waiting,
                onQuestionsChanged: (questions) => setState(() {
                  _questions = questions;
                  _done = null;
                }),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 8,
                children: [
                  if (_done == _Done.draftSaved)
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: StatusTag(
                        l10n.documentDraftSaved,
                        tone: StatusTone.positive,
                      ),
                    ),
                  if (template != null)
                    TextButton(
                      onPressed: waiting || !dirty
                          ? null
                          : () => _show(template.editable),
                      child: Text(l10n.documentUndo),
                    ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: canSave ? () => _saveDraft(ownName) : null,
                    child: Text(l10n.documentSaveDraft),
                  ),
                ],
              ),
              // Cambios guardados que aún no ve nadie: si al final no se quieren, se tiran
              // y sigue en uso lo que estaba.
              if (template != null &&
                  current != null &&
                  template.pendingChanges) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _discardingDraft
                            ? l10n.documentDiscardDraftAsk
                            : l10n.documentDiscardDraftHint,
                        style: _discardingDraft
                            ? text.bodyMedium?.copyWith(color: AppColors.danger)
                            : muted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (_discardingDraft) ...[
                      TextButton(
                        onPressed: waiting
                            ? null
                            : () => setState(() => _discardingDraft = false),
                        child: Text(l10n.cancel),
                      ),
                      const SizedBox(width: 4),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.danger,
                        ),
                        onPressed: waiting
                            ? null
                            : () => _discardDraft(template),
                        child: Text(l10n.documentDiscardConfirm),
                      ),
                    ] else
                      TextButton(
                        style: OptionTone.danger,
                        onPressed: waiting
                            ? null
                            : () => setState(() {
                                _discardingDraft = true;
                                _failure = null;
                              }),
                        child: Text(l10n.documentDiscardDraft),
                      ),
                  ],
                ),
              ],
              if (template != null) ...[
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.line),
                CheckboxListTile(
                  value: _validated,
                  onChanged: waiting
                      ? null
                      : (value) => setState(() => _validated = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.documentValidated, style: text.bodyLarge),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.documentPublishHint(template.nextNumber),
                        style: muted,
                      ),
                    ),
                    const SizedBox(width: 16),
                    FilledButton(
                      onPressed: canPublish
                          ? () => _run(_Done.published, () async {
                              await editor.publish(template, _content);
                              _validated = false;
                            })
                          : null,
                      child: Text(l10n.documentPublish),
                    ),
                  ],
                ),
              ],
              if (_done == _Done.published || _done == _Done.adopted) ...[
                const SizedBox(height: 12),
                NoticeBanner(
                  text: _done == _Done.published
                      ? l10n.documentPublished
                      : l10n.documentAdopted,
                  blocking: false,
                ),
              ],
            ],
          ),
        ),
        // Cada cuánto se firma no es parte del texto: va aparte y se guarda solo.
        if (template != null && kind == TemplateKind.consent) ...[
          const SizedBox(height: 14),
          ConsentValidityCard(template: template),
        ],
        if (template != null) ...[
          const SizedBox(height: 14),
          SettingsFrame(
            title: kind.single
                ? l10n.documentUseCard
                : l10n.documentNameAndUseCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!kind.single) ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _name,
                          maxLength: 120,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: l10n.documentName,
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (_done == _Done.saved)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Text(
                            l10n.settingsSaved,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      OutlinedButton(
                        onPressed:
                            waiting ||
                                ownName.isEmpty ||
                                ownName == template.name
                            ? null
                            : () => _run(
                                _Done.saved,
                                () => editor.rename(template, ownName),
                              ),
                        child: Text(l10n.settingsSave),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 4),
                ],
                if (current == null)
                  // Nunca publicado: nadie lo ha visto, así que se puede borrar.
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _discarding
                              ? l10n.documentDiscardAsk
                              : l10n.documentDiscardHint,
                          style: _discarding
                              ? text.bodyMedium?.copyWith(
                                  color: AppColors.danger,
                                )
                              : muted,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (_discarding) ...[
                        TextButton(
                          onPressed: waiting
                              ? null
                              : () => setState(() => _discarding = false),
                          child: Text(l10n.cancel),
                        ),
                        const SizedBox(width: 4),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.danger,
                          ),
                          onPressed: waiting ? null : () => _discard(template),
                          child: Text(l10n.documentDiscardConfirm),
                        ),
                      ] else
                        TextButton(
                          style: OptionTone.danger,
                          onPressed: waiting
                              ? null
                              : () => setState(() {
                                  _discarding = true;
                                  _failure = null;
                                }),
                          child: Text(l10n.documentDiscard),
                        ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: template.active
                            ? Text(
                                kind.single
                                    ? l10n.documentRetireHintSingle
                                    : l10n.documentRetireHintConsent,
                                style: muted,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  StatusTag(
                                    l10n.documentsRetired,
                                    tone: StatusTone.inactive,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(l10n.documentRetiredNote, style: muted),
                                ],
                              ),
                      ),
                      TextButton(
                        onPressed: waiting
                            ? null
                            : () => _run(
                                _Done.saved,
                                () => editor.setActive(
                                  template,
                                  active: !template.active,
                                ),
                              ),
                        child: Text(
                          template.active
                              ? l10n.documentRetire
                              : l10n.documentRestore,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
      ],
    );
  }
}
