import 'package:embed_shared/ui/widgets/inline_error.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/catalog_editor.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_failure_text.dart';

/// La categoría de un servicio o de un producto, en su ficha: se elige entre las que hay
/// o se crea aquí mismo, sin tener que salir a la lista.
class CatalogCategoryField extends ConsumerStatefulWidget {
  const CatalogCategoryField({
    required this.catalog,
    required this.kind,
    required this.selectedId,
    required this.onSelected,
    required this.missing,
    super.key,
  });

  final Catalog catalog;
  final CatalogKind kind;
  final String? selectedId;
  final void Function(String id) onSelected;

  /// Ya se ha tocado la ficha y sigue sin categoría: se dice, como lo demás que falta.
  final bool missing;

  @override
  ConsumerState<CatalogCategoryField> createState() =>
      _CatalogCategoryFieldState();
}

class _CatalogCategoryFieldState extends ConsumerState<CatalogCategoryField> {
  final _name = TextEditingController();

  /// Se ha pedido una categoría nueva. Sin ninguna todavía, se pide sin tener que tocar.
  bool _adding = false;
  bool _busy = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create(String name) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final added = await ref
          .read(catalogEditorProvider)
          .addCategory(widget.kind, name);
      _name.clear();
      _adding = false;
      widget.onSelected(added.id);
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
    final categories = widget.catalog.categoriesOf(widget.kind);
    final adding = _adding || categories.isEmpty;
    final typed = _name.text.trim();
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.catalogCategory,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        if (categories.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in categories)
                OptionButton(
                  label: category.name,
                  selected: widget.selectedId == category.id,
                  pill: true,
                  onTap: () => widget.onSelected(category.id),
                ),
              if (!adding)
                TextButton.icon(
                  style: TextButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: () => setState(() => _adding = true),
                  icon: const Icon(Icons.add, size: 20),
                  label: Text(l10n.catalogCategoryAdd),
                ),
            ],
          ),
        if (adding) ...[
          if (categories.isNotEmpty) const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: TextField(
                    controller: _name,
                    autofocus: categories.isNotEmpty,
                    onChanged: (_) => setState(() => _failure = null),
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) {
                      if (!_busy && typed.isNotEmpty) {
                        _create(typed);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: l10n.catalogCategoryNew,
                      counterText: '',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _busy || typed.isEmpty ? null : () => _create(typed),
                child: Text(l10n.catalogCategoryCreate),
              ),
              if (categories.isNotEmpty) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _adding = false;
                          _failure = null;
                          _name.clear();
                        }),
                  child: Text(l10n.cancel),
                ),
              ],
            ],
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 10),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        if (widget.missing && widget.selectedId == null && failure == null) ...[
          const SizedBox(height: 6),
          InlineError(
            categories.isEmpty
                ? l10n.catalogCategoryCreateFirst
                : l10n.catalogCategoryRequired,
            small: true,
          ),
        ]
        // La primera vez, qué es una categoría: todavía no hay ninguna que lo enseñe.
        else if (adding && categories.isEmpty && failure == null) ...[
          const SizedBox(height: 6),
          Text(
            l10n.catalogCategoryFirstHint,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ],
    );
  }
}
