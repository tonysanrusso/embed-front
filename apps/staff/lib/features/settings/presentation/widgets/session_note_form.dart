import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/session_notes_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/session_notes.dart';
import '../../domain/model/settings_failure.dart';
import 'note_fields_editor.dart';
import 'save_row.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// La ficha de una plantilla de notas de sesión: su nombre, sus campos y si se usa. No
/// tiene versiones: al guardar cambia para las notas que se escriban desde entonces. Sin
/// [template] es una nueva que aún no se ha guardado.
class SessionNoteForm extends ConsumerStatefulWidget {
  const SessionNoteForm({
    required this.template,
    required this.onCreated,
    super.key,
  });

  final NoteTemplate? template;

  /// Una nueva se acaba de guardar por primera vez, con ese identificador.
  final ValueChanged<String> onCreated;

  @override
  ConsumerState<SessionNoteForm> createState() => _SessionNoteFormState();
}

class _SessionNoteFormState extends ConsumerState<SessionNoteForm> {
  late final _name = TextEditingController(text: widget.template?.data.name);
  late List<NoteField> _fields = widget.template?.data.fields ?? const [];

  /// La tiene desde que se guarda por primera vez.
  late String? _id = widget.template?.id;
  bool _busy = false;
  bool _saved = false;
  SettingsFailure? _failure;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() => _saved = false));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await change();
      // Hasta que no se ve cómo ha quedado no se deja seguir.
      await ref.read(noteTemplatesProvider.future);
      _saved = true;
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
    final editor = ref.read(sessionNotesEditorProvider);
    final template = widget.template;
    final failure = _failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    final typed = NoteTemplateData(name: _name.text, fields: _fields).clean;
    final fresh = _id == null;
    // Recién guardada por primera vez, aún no ha llegado cómo ha quedado.
    final waiting = _busy || (!fresh && template == null);
    final dirty = typed != template?.data;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsFrame(
          title: l10n.notesFieldsCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.notesName,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              NoteFieldsEditor(
                fields: _fields,
                enabled: !waiting,
                onChanged: (fields) => setState(() {
                  _fields = fields;
                  _saved = false;
                }),
              ),
              if (typed.repeatedLabels)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.notesRepeatedLabels,
                    style: text.bodyMedium?.copyWith(color: AppColors.danger),
                  ),
                ),
              const SizedBox(height: 14),
              SaveRow(
                saved: _saved && !dirty,
                changed: fresh
                    ? typed.name.isNotEmpty || typed.fields.isNotEmpty
                    : template != null && dirty,
                onSave: waiting || !typed.valid || !dirty
                    ? null
                    : () => _run(() async {
                        if (template != null) {
                          await editor.save(template, typed);
                          return;
                        }
                        final created = await editor.create(typed);
                        _id = created;
                        widget.onCreated(created);
                      }),
              ),
            ],
          ),
        ),
        if (template != null) ...[
          const SizedBox(height: 14),
          SettingsFrame(
            title: l10n.documentUseCard,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    template.active
                        ? l10n.notesRetireHint
                        : l10n.notesRetiredNote,
                    style: muted,
                  ),
                ),
                TextButton(
                  onPressed: waiting
                      ? null
                      : () => _run(
                          () => editor.setActive(
                            template,
                            active: !template.active,
                          ),
                        ),
                  child: Text(
                    template.active ? l10n.notesRetire : l10n.notesRestore,
                  ),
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
