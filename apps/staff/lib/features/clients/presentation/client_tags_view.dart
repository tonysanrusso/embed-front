import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../l10n/app_localizations.dart';
import '../application/client_editor.dart';
import '../application/clients_ports.dart';
import '../domain/model/client_tag.dart';
import '../domain/model/clients_failure.dart';
import 'widgets/clients_failure_text.dart';
import '../../../core/ui/widgets/tag_chips.dart';
import 'widgets/tag_color.dart';

/// Las etiquetas del centro: se añaden, se les cambia el nombre o el color y se dejan de
/// ofrecer. Una etiqueta no se borra: quien la tenía la conserva.
class ClientTagsView extends ConsumerStatefulWidget {
  const ClientTagsView({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  ConsumerState<ClientTagsView> createState() => _ClientTagsViewState();
}

class _ClientTagsViewState extends ConsumerState<ClientTagsView> {
  static const _nameLength = 40;

  final _newName = TextEditingController();
  int? _newColor;

  /// La etiqueta que se está cambiando, con lo que lleva escrito.
  String? _editingId;
  final _editName = TextEditingController();
  int? _editColor;

  bool _busy = false;
  ClientsFailure? _failure;

  @override
  void dispose() {
    _newName.dispose();
    _editName.dispose();
    super.dispose();
  }

  /// Hace un cambio y, si sale, deja la pantalla como dice [done].
  Future<void> _run(
    Future<void> Function(ClientEditor editor) change,
    VoidCallback done,
  ) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await change(ref.read(clientEditorProvider));
      // Hasta que no se ve cómo ha quedado no se deja seguir.
      await ref.read(clientTagsProvider.future);
      done();
    } on ClientsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  void _add() => _run(
    (editor) => editor.createTag(name: _newName.text.trim(), color: _newColor),
    () {
      _newName.clear();
      _newColor = null;
    },
  );

  void _save(ClientTag tag) => _run(
    (editor) => editor.updateTag(
      ClientTag(
        id: tag.id,
        name: _editName.text.trim(),
        color: _editColor,
        active: tag.active,
      ),
    ),
    () => _editingId = null,
  );

  /// Deja de ofrecerla o vuelve a ofrecerla, con el nombre y el color que ya tenía.
  void _offer(ClientTag tag, {required bool active}) => _run(
    (editor) => editor.updateTag(
      ClientTag(id: tag.id, name: tag.name, color: tag.color, active: active),
    ),
    () => _editingId = null,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final loaded = ref.watch(clientTagsProvider);
    final tags = loaded.value ?? const <ClientTag>[];
    final offered = [
      for (final tag in tags)
        if (tag.active) tag,
    ];
    final retired = [
      for (final tag in tags)
        if (!tag.active) tag,
    ];
    final failure = _failure;

    Widget card({required Widget child, bool editing = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: editing
              ? Border.all(color: AppColors.accent, width: 1.5)
              : null,
        ),
        child: child,
      ),
    );

    Widget nameField(TextEditingController controller, String label) =>
        SizedBox(
          width: 320,
          child: TextField(
            controller: controller,
            onChanged: (_) => setState(() {}),
            maxLength: _nameLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: label, counterText: ''),
          ),
        );

    Widget row(ClientTag tag) {
      if (_editingId == tag.id) {
        return card(
          editing: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  nameField(_editName, l10n.tagsName),
                  const SizedBox(width: 14),
                  TagColorPicker(
                    selected: _editColor,
                    onChanged: _busy
                        ? null
                        : (color) => setState(() => _editColor = color),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _editingId = null;
                            _failure = null;
                          }),
                    child: Text(l10n.cancel),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: _busy ? null : () => _offer(tag, active: false),
                    child: Text(l10n.tagsRetire),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _busy || _editName.text.trim().isEmpty
                        ? null
                        : () => _save(tag),
                    child: Text(l10n.tagsSave),
                  ),
                ],
              ),
            ],
          ),
        );
      }
      return card(
        child: Row(
          children: [
            TagDot(color: tag.active ? tag.color : null),
            const SizedBox(width: 12),
            Expanded(
              child: tag.active
                  ? Text(tag.name, style: text.titleMedium)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tag.name,
                          style: text.titleMedium?.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                        Text(l10n.tagsRetiredAbout, style: muted),
                      ],
                    ),
            ),
            if (tag.active)
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _editingId = tag.id;
                        _editName.text = tag.name;
                        _editColor = tag.color;
                        _failure = null;
                      }),
                child: Text(l10n.tagsEdit),
              )
            else
              OutlinedButton(
                onPressed: _busy ? null : () => _offer(tag, active: true),
                child: Text(l10n.tagsRestore),
              ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: AppColors.stone,
      child: Column(
        children: [
          FlowTopBar(
            icon: Icons.close,
            tooltip: l10n.tagsClose,
            onPressed: widget.onClose,
            title: l10n.tagsTitle,
            about: loaded.hasValue ? l10n.tagsInUse(offered.length) : '',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(40, 24, 40, 28),
              children: [
                Text(l10n.tagsAbout, style: muted),
                const SizedBox(height: 16),
                if (loaded.hasError && !loaded.hasValue)
                  Row(
                    children: [
                      Expanded(child: Text(l10n.tagsLoadError, style: muted)),
                      TextButton(
                        onPressed: () => ref.invalidate(clientTagsProvider),
                        child: Text(l10n.retry),
                      ),
                    ],
                  )
                else if (!loaded.hasValue)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  if (failure != null) ...[
                    NoticeBanner(
                      text: clientsFailureText(
                        l10n,
                        failure,
                        fallback: l10n.tagsSaveError,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  card(
                    child: Row(
                      children: [
                        nameField(_newName, l10n.tagsNewName),
                        const SizedBox(width: 14),
                        TagColorPicker(
                          selected: _newColor,
                          onChanged: _busy
                              ? null
                              : (color) => setState(() => _newColor = color),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: _busy || _newName.text.trim().isEmpty
                              ? null
                              : _add,
                          child: Text(l10n.tagsAdd),
                        ),
                      ],
                    ),
                  ),
                  if (tags.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(l10n.tagsEmpty, style: text.bodyLarge),
                    ),
                  for (final tag in offered) row(tag),
                  if (retired.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(l10n.tagsRetiredTitle, style: text.labelSmall),
                    const SizedBox(height: 10),
                    for (final tag in retired) row(tag),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
