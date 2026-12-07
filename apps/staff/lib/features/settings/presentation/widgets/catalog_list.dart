import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/catalog_editor.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_failure_text.dart';

/// Una de las dos listas del catálogo: una tarjeta por categoría con lo suyo dentro, y lo
/// que se hace sobre las categorías.
class CatalogList extends ConsumerStatefulWidget {
  const CatalogList({
    required this.catalog,
    required this.kind,
    required this.currency,
    required this.showRetired,
    required this.onToggleRetired,
    required this.onOpenService,
    required this.onOpenProduct,
    required this.onAdd,
    super.key,
  });

  final Catalog catalog;
  final CatalogKind kind;
  final String currency;
  final bool showRetired;
  final VoidCallback onToggleRetired;
  final void Function(String id) onOpenService;
  final void Function(ProductItem product) onOpenProduct;

  /// Se añade uno; con [categoryId], dentro de esa categoría.
  final void Function({String? categoryId}) onAdd;

  @override
  ConsumerState<CatalogList> createState() => _CatalogListState();
}

class _CatalogListState extends ConsumerState<CatalogList> {
  final _search = TextEditingController();
  final _new = TextEditingController();
  final _name = TextEditingController();

  /// La categoría que se está cambiando.
  String? _editing;

  /// Se está escribiendo una categoría nueva.
  bool _adding = false;
  bool _busy = false;

  /// Lo que ha fallado, y dónde se dice: en la categoría que se cambiaba, o abajo si era
  /// una nueva.
  SettingsFailure? _failure;

  @override
  void dispose() {
    _search.dispose();
    _new.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(CatalogEditor editor) change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await change(ref.read(catalogEditorProvider));
      _editing = null;
      _adding = false;
      _new.clear();
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  /// Lo que se dice de un servicio junto a su nombre: lo que dura, o por qué no lo dice.
  String _about(AppLocalizations l10n, ServiceRow service) {
    if (service.phased) {
      return l10n.catalogRowPhased;
    }
    if (service.durationMinutes case final minutes?) {
      return l10n.catalogRowMinutes(minutes);
    }
    return l10n.catalogRowVariants;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final catalog = widget.catalog;
    final services = widget.kind == CatalogKind.service;
    final categories = catalog.categoriesOf(widget.kind);
    final retired = catalog.retired(widget.kind);
    final failure = _failure;
    final typed = _search.text.trim();
    final searching = typed.isNotEmpty;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    if (categories.isEmpty && catalog.total(widget.kind) == 0) {
      return _EmptyCatalog(
        title: services
            ? l10n.catalogEmptyServicesTitle
            : l10n.catalogEmptyProductsTitle,
        body: services
            ? l10n.catalogEmptyServicesBody
            : l10n.catalogEmptyProductsBody,
        action: services ? l10n.catalogFirstService : l10n.catalogFirstProduct,
        onAdd: widget.onAdd,
      );
    }

    // Lo que se ofrece se ordena dentro de su categoría; buscando solo se mira, y lo
    // retirado no tiene orden que cuidar. [place] es su puesto y [of] cuántos hay.
    VoidCallback? mover(
      Future<void> Function(CatalogEditor editor) move, {
      required bool can,
    }) => !can || searching || _busy ? null : () => _run(move);

    Widget serviceRow(
      ServiceRow service, {
      required bool offered,
      int place = 0,
      int of = 0,
    }) => _ItemRow(
      name: service.name,
      about: offered ? _about(l10n, service) : null,
      price: moneyText(service.price, widget.currency),
      offered: offered,
      sortable: offered && !searching && of > 1,
      onUp: mover(
        (editor) => editor.moveService(service.id, -1),
        can: offered && place > 0,
      ),
      onDown: mover(
        (editor) => editor.moveService(service.id, 1),
        can: offered && place < of - 1,
      ),
      onTap: () => widget.onOpenService(service.id),
    );

    Widget productRow(
      ProductItem product, {
      required bool offered,
      int place = 0,
      int of = 0,
    }) => _ItemRow(
      name: product.data.name,
      price: moneyText(product.data.price ?? 0, widget.currency),
      offered: offered,
      sortable: offered && !searching && of > 1,
      onUp: mover(
        (editor) => editor.moveProduct(product.id, -1),
        can: offered && place > 0,
      ),
      onDown: mover(
        (editor) => editor.moveProduct(product.id, 1),
        can: offered && place < of - 1,
      ),
      onTap: () => widget.onOpenProduct(product),
    );

    List<Widget> rows(String categoryId, {required bool offered}) {
      if (services) {
        final all = catalog.servicesIn(categoryId, offered: offered);
        return [
          for (final (index, service) in all.indexed)
            if (catalogNameMatches(service.name, typed))
              serviceRow(
                service,
                offered: offered,
                place: index,
                of: all.length,
              ),
        ];
      }
      final all = catalog.productsIn(categoryId, offered: offered);
      return [
        for (final (index, product) in all.indexed)
          if (catalogNameMatches(product.data.name, typed))
            productRow(product, offered: offered, place: index, of: all.length),
      ];
    }

    // Lo que ya no se ofrece y se quedó sin categoría: para volver a ofrecerlo hay que
    // darle una.
    final stray = !widget.showRetired
        ? const <Widget>[]
        : services
        ? [
            for (final service in catalog.strayServices)
              if (catalogNameMatches(service.name, typed))
                serviceRow(service, offered: false),
          ]
        : [
            for (final product in catalog.strayProducts)
              if (catalogNameMatches(product.data.name, typed))
                productRow(product, offered: false),
          ];

    final cards = <Widget>[
      for (final category in categories)
        if ([
              ...rows(category.id, offered: true),
              if (widget.showRetired) ...rows(category.id, offered: false),
            ]
            case final items when items.isNotEmpty || !searching)
          _CategoryCard(
            name: category.name,
            // Buscando solo se mira: ni el número, que no es el de lo que se ve, ni lo
            // que se hace sobre la categoría.
            count: searching
                ? null
                : services
                ? l10n.catalogServicesCount(catalog.offeredIn(category))
                : l10n.catalogProductsCount(catalog.offeredIn(category)),
            items: items,
            editTooltip: searching
                ? null
                : l10n.catalogCategoryEdit(category.name),
            addLabel: searching
                ? null
                : services
                ? l10n.catalogAddService
                : l10n.catalogAddProduct,
            onAdd: () => widget.onAdd(categoryId: category.id),
            onEdit: _busy
                ? null
                : () => setState(() {
                    _editing = category.id;
                    _adding = false;
                    _name.text = category.name;
                    _failure = null;
                  }),
            editor: _editing != category.id
                ? null
                : _CategoryEditor(
                    controller: _name,
                    busy: _busy,
                    inUse: catalog.offeredIn(category) > 0,
                    failure: failure,
                    onTyped: () => setState(() => _failure = null),
                    onCancel: () => setState(() {
                      _editing = null;
                      _failure = null;
                    }),
                    onSave:
                        _name.text.trim().isEmpty ||
                            _name.text.trim() == category.name
                        ? null
                        : () => _run(
                            (editor) => editor.renameCategory(
                              category.id,
                              _name.text.trim(),
                            ),
                          ),
                    onRemove: () =>
                        _run((editor) => editor.removeCategory(category.id)),
                  ),
          ),
      if (stray.isNotEmpty)
        _CategoryCard(name: l10n.catalogNoCategory, items: stray),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (catalog.total(widget.kind) >= catalogSearchFrom) ...[
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: services
                  ? l10n.catalogSearchServices
                  : l10n.catalogSearchProducts,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 14),
        ],
        for (final card in cards) ...[card, const SizedBox(height: 12)],
        if (searching && cards.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
            child: Text(l10n.catalogSearchNone(typed), style: muted),
          ),
        if (!searching) ...[
          const SizedBox(height: 4),
          if (_adding)
            Row(
              children: [
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: TextField(
                      controller: _new,
                      autofocus: true,
                      onChanged: (_) => setState(() => _failure = null),
                      maxLength: 80,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.catalogCategoryNew,
                        counterText: '',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _busy || _new.text.trim().isEmpty
                      ? null
                      : () => _run(
                          (editor) =>
                              editor.addCategory(widget.kind, _new.text.trim()),
                        ),
                  child: Text(l10n.catalogCategoryCreate),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _adding = false;
                          _failure = null;
                          _new.clear();
                        }),
                  child: Text(l10n.cancel),
                ),
              ],
            )
          else
            // En una pantalla estrecha el segundo pasa a la línea de abajo.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _adding = true;
                          _editing = null;
                          _failure = null;
                        }),
                  icon: const Icon(Icons.add, size: 20),
                  label: Text(l10n.catalogCategoryAdd),
                ),
                if (retired > 0)
                  TextButton(
                    onPressed: widget.onToggleRetired,
                    child: Text(
                      widget.showRetired
                          ? l10n.catalogHideRetired
                          : l10n.catalogShowRetired(retired),
                    ),
                  ),
              ],
            ),
          if (_adding && failure != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: settingsFailureText(l10n, failure)),
          ],
        ],
      ],
    );
  }
}

/// El catálogo antes de tener nada: qué es y por dónde se empieza.
class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({
    required this.title,
    required this.body,
    required this.action,
    required this.onAdd,
  });

  final String title;
  final String body;
  final String action;
  final void Function({String? categoryId}) onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 44, 32, 44),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.headlineMedium?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(
                body,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onAdd.call, child: Text(action)),
          ],
        ),
      ),
    );
  }
}

/// Una categoría con lo suyo dentro.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.name,
    required this.items,
    this.count,
    this.editTooltip,
    this.addLabel,
    this.onAdd,
    this.onEdit,
    this.editor,
  });

  final String name;

  /// Cuántos se ofrecen en ella, ya dicho; `null` si no es una categoría de verdad.
  final String? count;
  final List<Widget> items;

  /// Lo que dice el lápiz; `null` si no se puede cambiar.
  final String? editTooltip;

  /// Lo que dice su fila de añadir; `null` si aquí no se añade.
  final String? addLabel;
  final VoidCallback? onAdd;
  final VoidCallback? onEdit;

  /// Si se está cambiando, lo que sustituye a su cabecera.
  final Widget? editor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final count = this.count;
    final editTooltip = this.editTooltip;
    final addLabel = this.addLabel;
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (editor case final editor?)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
              child: editor,
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 10, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(child: Text(name, style: text.titleMedium)),
                        if (count != null) ...[
                          const SizedBox(width: 12),
                          Text(
                            count,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (editTooltip != null)
                    IconButton(
                      onPressed: onEdit,
                      tooltip: editTooltip,
                      color: AppColors.inkMuted,
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    )
                  else
                    // Sin lápiz la cabecera mide lo mismo.
                    const SizedBox(height: 48),
                ],
              ),
            ),
          for (final item in items) ...[
            const Divider(height: 1, indent: 22, color: AppColors.mist),
            item,
          ],
          if (addLabel != null) ...[
            const Divider(height: 1, indent: 22, color: AppColors.mist),
            InkWell(
              onTap: onAdd,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 22, 14),
                child: Row(
                  children: [
                    const Icon(Icons.add, size: 20, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Text(
                      addLabel,
                      style: text.bodyLarge?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// La cabecera de una categoría mientras se cambia: su nombre, y quitarla si se puede.
class _CategoryEditor extends StatelessWidget {
  const _CategoryEditor({
    required this.controller,
    required this.busy,
    required this.inUse,
    required this.failure,
    required this.onTyped,
    required this.onCancel,
    required this.onSave,
    required this.onRemove,
  });

  final TextEditingController controller;
  final bool busy;

  /// Tiene dentro algo que se ofrece: así no se puede quitar.
  final bool inUse;
  final SettingsFailure? failure;
  final VoidCallback onTyped;
  final VoidCallback onCancel;

  /// `null` mientras el nombre esté vacío o sea el que ya tiene.
  final VoidCallback? onSave;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final failure = this.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                autofocus: true,
                onChanged: (_) => onTyped(),
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.catalogCategoryName,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: busy ? null : onCancel,
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: busy ? null : onSave,
              child: Text(l10n.settingsSave),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Lo que no se puede hacer se explica, en vez de dejar un botón que falla.
        if (inUse)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 6),
            child: Text(
              l10n.catalogCategoryKeep,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.danger,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              onPressed: busy ? null : onRemove,
              child: Text(l10n.catalogCategoryRemove),
            ),
          ),
        if (failure != null) ...[
          const SizedBox(height: 8),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
      ],
    );
  }
}

/// Un servicio o un producto en la lista.
class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.name,
    required this.price,
    required this.offered,
    required this.onTap,
    this.about,
    required this.sortable,
    this.onUp,
    this.onDown,
  });

  /// Lleva las flechas para subirlo o bajarlo dentro de su categoría.
  final bool sortable;

  /// Lo sube un puesto; `null` si es el primero o no se puede ahora.
  final VoidCallback? onUp;

  /// Lo baja un puesto; `null` si es el último o no se puede ahora.
  final VoidCallback? onDown;

  final String name;

  /// Lo que se cuenta de uno que se ofrece; de uno retirado basta con decir que lo está.
  final String? about;
  final String price;
  final bool offered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final about = this.about;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 15, 14, 15),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: text.bodyLarge?.copyWith(
                  color: offered ? AppColors.ink : AppColors.inkMuted,
                ),
              ),
            ),
            if (!offered)
              StatusTag(l10n.catalogRetired, tone: StatusTone.inactive)
            else if (about != null)
              Text(about, style: muted),
            SizedBox(
              width: 120,
              child: Text(
                price,
                textAlign: TextAlign.end,
                style: text.titleMedium?.copyWith(
                  color: offered ? null : AppColors.inkMuted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // El orden, discreto: dos flechas pequeñas, apagadas en los extremos.
            if (sortable) ...[
              IconButton(
                onPressed: onUp,
                tooltip: l10n.listMoveUp(name),
                visualDensity: VisualDensity.compact,
                iconSize: 20,
                color: AppColors.inkSoft,
                icon: const Icon(Icons.arrow_upward),
              ),
              IconButton(
                onPressed: onDown,
                tooltip: l10n.listMoveDown(name),
                visualDensity: VisualDensity.compact,
                iconSize: 20,
                color: AppColors.inkSoft,
                icon: const Icon(Icons.arrow_downward),
              ),
            ],
            const Icon(Icons.chevron_right, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}
