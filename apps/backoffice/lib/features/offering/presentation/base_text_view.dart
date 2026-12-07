import 'package:embed_shared/templates/template_content.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/templates/template_content_editor.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/widgets/panel_card.dart';
import '../../../core/ui/widgets/panel_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../application/base_texts_editor.dart';
import '../domain/model/base_text.dart';
import '../domain/model/offer_country.dart';
import '../domain/model/offering_failure.dart';
import 'widgets/offered_list_screen.dart';
import 'widgets/offering_failure_text.dart';
import 'widgets/template_text.dart';

/// Un texto base, para escribirlo: lo que dice —que se publica como una versión nueva— y
/// su nombre y si se ofrece. Sin [text] es uno nuevo, que nace con su versión 1 publicada.
class BaseTextView extends ConsumerStatefulWidget {
  const BaseTextView({
    required this.country,
    required this.text,
    required this.onClose,
    super.key,
  });

  final OfferCountry country;

  /// El que se cambia; `null` para dar de alta uno.
  final BaseText? text;

  /// Se cierra: al crear uno, o al salir.
  final VoidCallback onClose;

  @override
  ConsumerState<BaseTextView> createState() => _BaseTextViewState();
}

class _BaseTextViewState extends ConsumerState<BaseTextView> {
  late final _name = TextEditingController(text: widget.text?.name);
  late final _body = TextEditingController(text: widget.text?.content.body);
  late List<TemplateQuestion> _questions =
      widget.text?.content.questions ?? const [];

  /// Qué es; en uno nuevo, `null` mientras no se ha elegido.
  late TemplateKind? _kind = widget.text?.kind;
  late bool _active = widget.text?.active ?? true;

  /// Cambia cuando las preguntas se sustituyen enteras, para que su editor empiece de
  /// cero.
  int _resets = 0;

  /// Se está confirmando la publicación.
  bool _asking = false;

  /// Se ha pedido salir con cambios, y se está preguntando.
  bool _leaving = false;
  bool _busy = false;
  String? _notice;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name.addListener(_typed);
    _body.addListener(_typed);
  }

  @override
  void dispose() {
    _name.dispose();
    _body.dispose();
    super.dispose();
  }

  /// Lo escrito la última vez que cambió: los campos avisan también al mover el cursor.
  late var _written = (_name.text, _body.text);

  // Lo que se dijo de lo anterior ya no vale para lo que se está escribiendo.
  void _typed() {
    final written = (_name.text, _body.text);
    if (written == _written) {
      return;
    }
    _written = written;
    setState(() {
      _notice = null;
      _leaving = false;
    });
  }

  /// Lo que se está viendo, tal como se publicaría.
  TemplateContent get _content => TemplateContent(
    body: _body.text.trim(),
    questions: _kind?.questionnaire ?? false
        ? [for (final question in _questions) question.clean]
        : const [],
  );

  Future<void> _run(
    Future<void> Function() change, {
    required String fallback,
    String? done,
    bool close = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _leaving = false;
    });
    try {
      await change();
      if (!mounted) {
        return;
      }
      if (close) {
        widget.onClose();
        return;
      }
      _notice = done;
      _asking = false;
    } on OfferingFailure catch (failure) {
      _error = offeringFailureText(
        l10n,
        failure,
        nameTaken: l10n.baseTextNameTaken,
        fallback: fallback,
      );
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final words = templateWords(l10n);
    final theme = Theme.of(context).textTheme;
    final muted = theme.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final dates = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final editor = ref.read(baseTextsEditorProvider);
    final country = widget.country;
    final text = widget.text;
    final kind = _kind;
    final content = _content;
    final name = _name.text.trim();
    final valid = kind != null && content.validFor(kind);
    final contentChanged =
        content != (text?.content ?? const TemplateContent());
    final useChanged =
        text != null && (name != text.name || _active != text.active);
    final unsaved = text == null
        ? name.isNotEmpty || contentChanged
        : contentChanged || useChanged;
    final error = _error;
    final notice = _notice;

    void back() {
      if (unsaved) {
        setState(() => _leaving = true);
      } else {
        widget.onClose();
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Por dónde se vuelve y de qué texto se trata, siempre a la vista.
        Padding(
          padding: const EdgeInsets.fromLTRB(40, 20, 40, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: _busy ? null : back,
                icon: const Icon(Icons.chevron_left),
                label: Text(l10n.sectionBaseTexts),
              ),
              const SizedBox(height: 8),
              Text(text?.name ?? l10n.baseTextNew, style: theme.headlineLarge),
              const SizedBox(height: 4),
              Text(
                text == null
                    ? country.name
                    : l10n.baseTextSummary(
                        templateKindName(l10n, text.kind),
                        country.name,
                        text.version,
                        dates.format(text.publishedOn),
                      ),
                style: muted,
              ),
              if (_leaving) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.baseTextUnsaved,
                        style: theme.bodyLarge?.copyWith(color: AppColors.ink),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _leaving = false),
                      child: Text(l10n.catalogKeepEditing),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: widget.onClose,
                      child: Text(l10n.catalogLeave),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(40, 4, 40, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (notice != null) ...[
                  NoticeBanner(text: notice, blocking: false),
                  const SizedBox(height: 14),
                ],
                if (error != null) ...[
                  NoticeBanner(text: error),
                  const SizedBox(height: 14),
                ],
                if (text == null) ...[
                  PanelCard(
                    title: l10n.baseTextKindCard,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in TemplateKind.values)
                            OptionButton(
                              pill: true,
                              label: templateKindName(l10n, option),
                              selected: kind == option,
                              onTap: _busy
                                  ? null
                                  : () => setState(() {
                                      _kind = option;
                                      _resets++;
                                    }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      PanelTextField(
                        controller: _name,
                        label: l10n.baseTextName,
                        maxLength: 120,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                if (kind != null)
                  PanelCard(
                    title: l10n.baseTextContentCard,
                    children: [
                      if (_asking && text != null) ...[
                        Text(
                          l10n.baseTextPublishAsk(text.version + 1, text.name),
                          style: theme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(l10n.baseTextPublishAbout, style: muted),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => setState(() => _asking = false),
                              child: Text(l10n.cancel),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              onPressed: _busy
                                  ? null
                                  : () => _run(
                                      () => editor.publish(
                                        country.code,
                                        text,
                                        content,
                                      ),
                                      fallback: l10n.baseTextPublishError,
                                      done: l10n.baseTextPublished(
                                        text.version + 1,
                                      ),
                                    ),
                              child: Text(l10n.baseTextPublishConfirm),
                            ),
                          ],
                        ),
                      ] else ...[
                        const SizedBox(height: 6),
                        TemplateContentEditor(
                          words: words,
                          kind: kind,
                          body: _body,
                          questions: _questions,
                          questionsKey: ValueKey(_resets),
                          enabled: !_busy,
                          onQuestionsChanged: (questions) => setState(() {
                            _questions = questions;
                            _notice = null;
                            _leaving = false;
                          }),
                        ),
                        if (!kind.questionnaire && content.body.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                            decoration: const BoxDecoration(
                              color: AppColors.stone,
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.baseTextPreview,
                                  style: theme.labelSmall,
                                ),
                                const SizedBox(height: 6),
                                Text.rich(
                                  templatePreview(
                                    words,
                                    content.body,
                                    theme.bodyMedium?.copyWith(
                                      color: AppColors.graphiteRaised,
                                      height: 1.55,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (text == null)
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FilledButton(
                              onPressed: _busy || !valid || name.isEmpty
                                  ? null
                                  : () => _run(
                                      () => editor.create(
                                        country.code,
                                        kind,
                                        name,
                                        content,
                                      ),
                                      fallback: l10n.baseTextPublishError,
                                      close: true,
                                    ),
                              child: Text(l10n.baseTextCreate),
                            ),
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.baseTextPublishHint(text.version + 1),
                                  style: muted,
                                ),
                              ),
                              TextButton(
                                onPressed: _busy || !contentChanged
                                    ? null
                                    : () {
                                        _body.text = text.content.body;
                                        setState(() {
                                          _questions = text.content.questions;
                                          _resets++;
                                        });
                                      },
                                child: Text(l10n.baseTextUndo),
                              ),
                              const SizedBox(width: 10),
                              FilledButton(
                                onPressed: _busy || !valid || !contentChanged
                                    ? null
                                    : () => setState(() {
                                        _asking = true;
                                        _notice = null;
                                        _error = null;
                                      }),
                                child: Text(
                                  l10n.baseTextPublish(text.version + 1),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ],
                  ),
                if (text != null) ...[
                  const SizedBox(height: 14),
                  PanelCard(
                    title: l10n.baseTextUseCard,
                    children: [
                      const SizedBox(height: 6),
                      PanelTextField(
                        controller: _name,
                        label: l10n.baseTextName,
                        maxLength: 120,
                      ),
                      OfferedSwitch(
                        value: _active,
                        hint: l10n.baseTextOfferedHint,
                        onChanged: _busy
                            ? null
                            : (on) => setState(() {
                                _active = on;
                                _notice = null;
                                _leaving = false;
                              }),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: OutlinedButton(
                          onPressed: _busy || !useChanged || name.isEmpty
                              ? null
                              : () => _run(
                                  () => editor.update(
                                    country.code,
                                    text,
                                    name: name,
                                    active: _active,
                                  ),
                                  fallback: l10n.offeredSaveError,
                                  done: l10n.baseTextSaved,
                                ),
                          child: Text(l10n.save),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
