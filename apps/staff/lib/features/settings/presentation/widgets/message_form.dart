import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/messages_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/center_messages.dart';
import '../../domain/model/settings_failure.dart';
import 'message_text.dart';
import 'save_row.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// La ficha de un mensaje: su texto, los datos que se rellenan solos y, al lado, cómo le
/// llega a la clienta con una cita de ejemplo y los datos reales del centro.
class MessageForm extends ConsumerStatefulWidget {
  const MessageForm({required this.message, super.key});

  final CenterMessage message;

  @override
  ConsumerState<MessageForm> createState() => _MessageFormState();
}

class _MessageFormState extends ConsumerState<MessageForm> {
  late final _subject = TextEditingController(
    text: widget.message.text.subject,
  );
  late final _body = TextEditingController(text: widget.message.text.body);
  final _subjectFocus = FocusNode();
  final _bodyFocus = FocusNode();

  /// Lo último en lo que se ha escrito es el asunto: ahí van los datos que se toquen,
  /// aunque al tocarlos el campo pierda el cursor.
  bool _inSubject = false;

  /// Se ha pedido volver al texto propuesto y falta confirmarlo.
  bool _confirmingReset = false;
  bool _busy = false;
  bool _justSaved = false;
  bool _justReset = false;
  SettingsFailure? _failure;

  MessageKind get _kind => widget.message.kind;
  MessageChannel get _channel => widget.message.channel;
  bool get _email => _channel == MessageChannel.email;

  @override
  void initState() {
    super.initState();
    _subject.addListener(_typed);
    _body.addListener(_typed);
    _subjectFocus.addListener(() {
      if (_subjectFocus.hasFocus) {
        _inSubject = true;
      }
    });
    _bodyFocus.addListener(() {
      if (_bodyFocus.hasFocus) {
        _inSubject = false;
      }
    });
  }

  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    _subjectFocus.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  // Lo que se dijo de lo anterior ya no vale para lo que se está escribiendo.
  void _typed() => setState(() {
    _justSaved = false;
    _justReset = false;
    _failure = null;
  });

  MessageText get _text =>
      MessageText(subject: _email ? _subject.text : '', body: _body.text);

  /// Pone un dato donde está el cursor: en el asunto si es lo último en lo que se ha
  /// escrito, y si no en el texto. Sin cursor, al final.
  void _insert(MessageField field) {
    final target = _inSubject ? _subject : _body;
    final value = target.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    target.value = TextEditingValue(
      text: value.text.replaceRange(start, end, field.token),
      selection: TextSelection.collapsed(offset: start + field.token.length),
    );
  }

  Future<void> _run(
    Future<void> Function(MessagesEditor editor) change, {
    required bool reset,
  }) async {
    setState(() {
      _busy = true;
      _failure = null;
      _confirmingReset = false;
    });
    try {
      await change(ref.read(messagesEditorProvider));
      // Hasta que no se ve cómo ha quedado no se deja seguir.
      final messages = await ref.read(centerMessagesProvider.future);
      final saved = messages
          .where((m) => m.kind == _kind && m.channel == _channel)
          .firstOrNull;
      if (saved != null && mounted) {
        // Lo que se ve es lo guardado: sin espacios de más, o el texto propuesto.
        _subject.text = saved.text.subject;
        _body.text = saved.text.body;
      }
      _justSaved = !reset;
      _justReset = reset;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final message = widget.message;
    final typed = _text;
    final flaw = typed.flawFor(_kind, _channel);
    final dirty = typed.clean != message.text;
    final failure = _failure;

    final business = ref.watch(businessSheetProvider);
    final contact = ref.watch(branchContactProvider);
    // Con un servicio del centro el ejemplo se parece más a lo que enviará.
    final service = ref
        .watch(catalogProvider)
        .value
        ?.services
        .where((service) => service.active)
        .firstOrNull
        ?.name;
    final sample = business.hasValue && contact.hasValue
        ? messageSample(
            l10n,
            kind: _kind,
            now: DateTime.now(),
            centerName: business.requireValue.data.tradeName,
            contact: contact.requireValue,
            service: service,
          )
        : null;
    final preview = sample == null ? null : typed.clean.filled(sample);
    // Lo que el texto pide y el centro no tiene puesto: le llegaría un hueco.
    final missing = sample == null
        ? const <MessageField>[]
        : [
            for (final field in typed.used)
              if (sample[field]!.isEmpty) field,
          ];

    final flawText = switch (flaw) {
      MessageFlaw.strangeField => l10n.messageFlawStrange(
        typed.strangerIn(_kind, _channel)!,
      ),
      MessageFlaw.looseBraces => l10n.messageFlawBraces,
      MessageFlaw.noBody || MessageFlaw.noSubject || null => null,
    };

    return SettingsFrame(
      title: l10n.messageTextCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_email) ...[
                      TextField(
                        controller: _subject,
                        focusNode: _subjectFocus,
                        enabled: !_busy,
                        maxLength: MessageText.maxSubject,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: l10n.messageSubject,
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _body,
                      focusNode: _bodyFocus,
                      enabled: !_busy,
                      minLines: 6,
                      maxLines: null,
                      maxLength: MessageText.maxBody,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.messageBody,
                        alignLabelWithHint: true,
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(l10n.messageFieldsHint, style: muted),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final field in _kind.fieldsFor(_channel))
                          OptionButton(
                            label: messageFieldName(l10n, field),
                            selected: false,
                            pill: true,
                            onTap: _busy ? null : () => _insert(field),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.messagePreviewCard, style: text.labelSmall),
                    const SizedBox(height: 10),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.stone,
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: preview == null
                            ? const Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_email && preview.subject.isNotEmpty) ...[
                                    Text(
                                      preview.subject,
                                      style: text.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  Text(
                                    preview.body,
                                    style: text.bodyMedium?.copyWith(
                                      color: AppColors.graphiteRaised,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.messagePreviewHint,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                    for (final field in missing) ...[
                      const SizedBox(height: 10),
                      NoticeBanner(
                        text: switch (field) {
                          MessageField.centerAddress =>
                            l10n.messageMissingAddress,
                          MessageField.centerPhone => l10n.messageMissingPhone,
                          _ => l10n.messageMissingWhatsapp,
                        },
                        blocking: false,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (flawText != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: flawText),
          ],
          if (failure != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: settingsFailureText(l10n, failure)),
          ],
          if (_justReset) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: l10n.messageResetDone, blocking: false),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 14),
          if (_confirmingReset)
            Row(
              children: [
                Expanded(
                  child: Text(l10n.messageResetConfirm, style: text.bodyMedium),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () => setState(() => _confirmingReset = false),
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _run(
                    (editor) => editor.reset(_kind, _channel),
                    reset: true,
                  ),
                  child: Text(l10n.messageResetYes),
                ),
              ],
            )
          else
            Row(
              spacing: 8,
              children: [
                // Solo hay a qué volver si el centro ha escrito el suyo.
                if (message.custom)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _confirmingReset = true),
                    child: Text(l10n.messageReset),
                  ),
                Expanded(
                  child: SaveRow(
                    saved: _justSaved,
                    changed: dirty,
                    onSave: _busy || flaw != null || !dirty
                        ? null
                        : () => _run(
                            (editor) => editor.save(_kind, _channel, typed),
                            reset: false,
                          ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
