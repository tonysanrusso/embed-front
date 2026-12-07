import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/list_editor_parts.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/session_notes.dart';
import 'list_editor_words.dart';

/// Cómo se llama una forma de rellenar un campo.
String _noteFieldKindName(AppLocalizations l10n, NoteFieldKind kind) =>
    switch (kind) {
      NoteFieldKind.text => l10n.noteFieldText,
      NoteFieldKind.number => l10n.noteFieldNumber,
      NoteFieldKind.select => l10n.noteFieldSelect,
      NoteFieldKind.productLot => l10n.noteFieldProductLot,
    };

/// Un campo en una línea: «Elegir de una lista: I, II, III · Obligatorio», o lo que le
/// falta para poder guardarse.
String _noteFieldSummary(AppLocalizations l10n, NoteField field) =>
    switch (field.flaw) {
      NoteFieldFlaw.noLabel => l10n.noteFieldFlawLabel,
      NoteFieldFlaw.options => l10n.noteFieldFlawOptions,
      null => [
        field.kind == NoteFieldKind.select
            ? l10n.noteFieldSelectOf(field.options.join(', '))
            : _noteFieldKindName(l10n, field.kind),
        if (field.required) l10n.noteFieldRequiredShort,
      ].join(' · '),
    };

/// Los campos de una plantilla de notas, para cambiarlos: cada uno se resume en una línea
/// y se abre para decir cómo se llama, cómo se rellena y si es obligatorio. Se ordenan con
/// las flechas.
class NoteFieldsEditor extends StatefulWidget {
  const NoteFieldsEditor({
    required this.fields,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  final List<NoteField> fields;
  final ValueChanged<List<NoteField>> onChanged;
  final bool enabled;

  @override
  State<NoteFieldsEditor> createState() => _NoteFieldsEditorState();
}

class _NoteFieldsEditorState extends State<NoteFieldsEditor> {
  /// El servidor no admite más en una plantilla, ni más opciones en un campo.
  static const _maxFields = 40;
  static const _maxOptions = 50;

  /// El puesto del que está abierto. Un campo no tiene más identidad que su puesto.
  int? _open;

  /// Cambia cuando las casillas dejan de ser las mismas, para que ninguna herede lo
  /// escrito en otra.
  int _revision = 0;

  void _replace(int index, NoteField field) => widget.onChanged([
    for (var i = 0; i < widget.fields.length; i++)
      if (i == index) field else widget.fields[i],
  ]);

  /// Un cambio que mueve los puestos: se cierra el abierto.
  void _reshape(List<NoteField> fields, {int? open}) {
    setState(() {
      _open = open;
      _revision++;
    });
    widget.onChanged(fields);
  }

  void _move(int index, int by) {
    final moved = [...widget.fields];
    final field = moved.removeAt(index);
    moved.insert(index + by, field);
    _reshape(moved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final words = listEditorWords(l10n);
    final text = Theme.of(context).textTheme;
    final fields = widget.fields;
    final enabled = widget.enabled;

    Widget closed(int index, NoteField field) {
      final label = field.label.trim();
      return OrderedRow(
        words: words,
        onUp: enabled && index > 0 ? () => _move(index, -1) : null,
        onDown: enabled && index < fields.length - 1
            ? () => _move(index, 1)
            : null,
        onOpen: enabled
            ? () => setState(() {
                _open = index;
                _revision++;
              })
            : null,
        onRemove: enabled
            ? () => _reshape([
                for (var i = 0; i < fields.length; i++)
                  if (i != index) fields[i],
              ])
            : null,
        child: EntryLine(
          title:
              '${index + 1}. ${label.isEmpty ? l10n.noteFieldUnnamed : label}',
          summary: _noteFieldSummary(l10n, field),
          flawed: field.flaw != null,
        ),
      );
    }

    Widget open(int index, NoteField field) => OpenEntry(
      words: words,
      onDone: () => setState(() => _open = null),
      children: [
        InlineField(
          key: ValueKey('label-$_revision'),
          initial: field.label,
          label: l10n.noteFieldLabel(index + 1),
          maxLength: 80,
          enabled: enabled,
          onChanged: (value) => _replace(index, field.withLabel(value)),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in NoteFieldKind.values)
              OptionButton(
                label: _noteFieldKindName(l10n, kind),
                selected: field.kind == kind,
                pill: true,
                onTap: enabled
                    ? () {
                        setState(() => _revision++);
                        _replace(index, field.withKind(kind));
                      }
                    : null,
              ),
          ],
        ),
        if (field.kind == NoteFieldKind.select)
          OptionsEditor(
            words: words,
            keyPrefix: 'option-$_revision',
            options: field.options,
            // Una lista sin opciones no se puede rellenar.
            min: 1,
            max: _maxOptions,
            enabled: enabled,
            onChanged: (i, value) =>
                _replace(index, field.withOption(i, value)),
            onRemoved: (i) {
              setState(() => _revision++);
              _replace(index, field.withoutOption(i));
            },
            onAdded: () => _replace(index, field.withNewOption()),
          ),
        CheckboxListTile(
          value: field.required,
          onChanged: enabled
              ? (value) => _replace(
                  index,
                  field.withRequired(required: value ?? false),
                )
              : null,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.noteFieldRequired, style: text.bodyLarge),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          const Divider(height: 1, color: AppColors.line),
          if (i == _open) open(i, fields[i]) else closed(i, fields[i]),
        ],
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            onPressed: enabled && fields.length < _maxFields
                ? () => _reshape([
                    ...fields,
                    const NoteField.fresh(),
                  ], open: fields.length)
                : null,
            child: Text(l10n.noteFieldAdd),
          ),
        ),
      ],
    );
  }
}
