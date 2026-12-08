import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_failure_text.dart';

/// Una cosa con nombre de una lista de Ajustes: un nivel, un espacio, una máquina.
class NamedEntry {
  const NamedEntry({required this.id, required this.name, this.note});

  final String id;
  final String name;

  /// Lo que se dice a su lado: «Lo tienen 2 personas».
  final String? note;
}

/// Una lista de cosas que solo tienen nombre: añadir una, cambiarle el nombre o quitarla.
/// Cada cambio se guarda al momento; lo que hagan [onAdd], [onRename] y [onRemove] puede
/// lanzar `SettingsFailure`, y se dice debajo.
class NamedListForm extends StatefulWidget {
  const NamedListForm({
    required this.entries,
    required this.hint,
    required this.newLabel,
    required this.onAdd,
    required this.onRename,
    required this.onRemove,
    this.onMove,
    this.maxLength = 60,
    this.suggestions = const [],
    this.suggestionsLabel,
    super.key,
  });

  final List<NamedEntry> entries;

  /// Para qué sirve la lista, encima de ella.
  final String hint;

  /// La etiqueta del campo con el que se añade: «Nivel nuevo».
  final String newLabel;
  final Future<void> Function(String name) onAdd;
  final Future<void> Function(String id, String name) onRename;
  final Future<void> Function(String id) onRemove;

  /// Sube (-1) o baja (1) una un sitio. Sin ello la lista no tiene orden que cambiar.
  final Future<void> Function(String id, int step)? onMove;
  final int maxLength;

  /// Nombres habituales que se añaden con un toque. Los que ya están no se ofrecen.
  final List<String> suggestions;

  /// Lo que se dice delante de los habituales.
  final String? suggestionsLabel;

  @override
  State<NamedListForm> createState() => _NamedListFormState();
}

class _NamedListFormState extends State<NamedListForm> {
  final _new = TextEditingController();
  final _name = TextEditingController();

  /// A quién se le está cambiando el nombre.
  String? _renaming;
  bool _busy = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _new.dispose();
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
      _renaming = null;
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
    final failure = _failure;
    final typedNew = _new.text.trim();
    final typedName = _name.text.trim();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final onMove = widget.onMove;
    final taken = {
      for (final entry in widget.entries) entry.name.toLowerCase(),
    };
    final suggestions = [
      for (final name in widget.suggestions)
        if (!taken.contains(name.toLowerCase())) name,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.hint, style: muted),
        const SizedBox(height: 6),
        for (final (index, entry) in widget.entries.indexed) ...[
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _renaming == entry.id
                ? Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _name,
                          autofocus: true,
                          onChanged: (_) => setState(() => _failure = null),
                          maxLength: widget.maxLength,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(counterText: ''),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() => _renaming = null),
                        child: Text(l10n.cancel),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed:
                            _busy ||
                                typedName.isEmpty ||
                                typedName == entry.name
                            ? null
                            : () => _run(
                                () => widget.onRename(entry.id, typedName),
                              ),
                        child: Text(l10n.settingsSave),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      if (onMove != null) ...[
                        IconButton(
                          tooltip: l10n.listMoveUp(entry.name),
                          onPressed: _busy || index == 0
                              ? null
                              : () => _run(() => onMove(entry.id, -1)),
                          icon: const Icon(Icons.arrow_upward),
                        ),
                        IconButton(
                          tooltip: l10n.listMoveDown(entry.name),
                          onPressed: _busy || index == widget.entries.length - 1
                              ? null
                              : () => _run(() => onMove(entry.id, 1)),
                          icon: const Icon(Icons.arrow_downward),
                        ),
                        const SizedBox(width: 8),
                      ],
                      SizedBox(
                        width: 240,
                        child: Text(entry.name, style: text.titleMedium),
                      ),
                      Expanded(child: Text(entry.note ?? '', style: muted)),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _renaming = entry.id;
                                _name.text = entry.name;
                                _failure = null;
                              }),
                        child: Text(l10n.teamLevelRename),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _run(() => widget.onRemove(entry.id)),
                        child: Text(l10n.teamLevelRemove),
                      ),
                    ],
                  ),
          ),
        ],
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              width: 320,
              child: TextField(
                controller: _new,
                onChanged: (_) => setState(() => _failure = null),
                maxLength: widget.maxLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: widget.newLabel,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: _busy || typedNew.isEmpty
                  ? null
                  : () => _run(() async {
                      await widget.onAdd(typedNew);
                      _new.clear();
                    }),
              child: Text(l10n.teamLevelAdd),
            ),
          ],
        ),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (widget.suggestionsLabel case final label?)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: Text(label, style: muted),
                ),
              for (final name in suggestions)
                _Suggestion(
                  name: name,
                  onTap: _busy ? null : () => _run(() => widget.onAdd(name)),
                ),
            ],
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
      ],
    );
  }
}

/// Un nombre habitual que se añade a la lista con un toque.
class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.name, required this.onTap});

  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(20));
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).listSuggestionAdd(name),
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 16, 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, size: 18, color: AppColors.accent),
                const SizedBox(width: 6),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
