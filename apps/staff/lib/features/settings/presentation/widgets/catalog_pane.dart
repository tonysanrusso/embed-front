import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/unsaved_changes.dart';
import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/catalog_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/settings_failure.dart';
import 'catalog_deposit_form.dart';
import 'catalog_prices_form.dart';
import 'catalog_product_form.dart';
import 'catalog_requirements_form.dart';
import 'catalog_resources_form.dart';
import 'catalog_service_form.dart';
import 'catalog_timing_form.dart';
import 'catalog_variants_form.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// El apartado «Catálogo»: lo que el centro hace y lo que vende, por categorías, y la
/// ficha de cada cosa al tocarla.
class CatalogPane extends ConsumerStatefulWidget {
  const CatalogPane({
    required this.currency,
    required this.onChanged,
    required this.clinicalRecord,
    required this.clinicalPhotos,
    super.key,
  });

  /// La moneda del centro, en la que van todos los precios.
  final String currency;

  /// Ha cambiado el catálogo: quien lo tenga leído tiene que volver a leerlo.
  final VoidCallback onChanged;

  /// Lo que el centro lleva: sin ficha clínica un servicio no pide documentos, y sin
  /// fotos clínicas no pide fotos.
  final bool clinicalRecord;
  final bool clinicalPhotos;

  @override
  ConsumerState<CatalogPane> createState() => _CatalogPaneState();
}

class _CatalogPaneState extends ConsumerState<CatalogPane> {
  CatalogKind _kind = CatalogKind.service;

  /// Se está viendo una ficha y no la lista.
  bool _editing = false;

  /// El servicio de la ficha abierta; `null` si es uno nuevo o es un producto.
  String? _serviceId;

  /// El producto de la ficha abierta; `null` si es uno nuevo o es un servicio.
  ProductItem? _product;

  /// Cada ficha que se abre empieza de cero.
  int _opened = 0;
  bool _showRetired = false;

  void _open({String? serviceId, ProductItem? product}) => setState(() {
    _editing = true;
    _serviceId = serviceId;
    _product = product;
    _opened++;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(catalogProvider);
    final catalog = loaded.hasValue ? loaded.requireValue : null;
    final serviceId = _serviceId;
    final services = _kind == CatalogKind.service;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_editing || catalog == null) ...[
            Text(
              l10n.settingsCatalog,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                OptionButton(
                  label: l10n.catalogServices,
                  selected: services,
                  pill: true,
                  onTap: () => setState(() => _kind = CatalogKind.service),
                ),
                OptionButton(
                  label: l10n.catalogProducts,
                  selected: !services,
                  pill: true,
                  onTap: () => setState(() => _kind = CatalogKind.product),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SettingsCard(
              title: services
                  ? l10n.catalogServicesCard
                  : l10n.catalogProductsCard,
              value: loaded,
              onRetry: () => ref.invalidate(catalogProvider),
              builder: (catalog) => _CatalogList(
                key: ValueKey(_kind),
                catalog: catalog,
                kind: _kind,
                currency: widget.currency,
                showRetired: _showRetired,
                onToggleRetired: () =>
                    setState(() => _showRetired = !_showRetired),
                onOpenService: (id) => _open(serviceId: id),
                onOpenProduct: (product) => _open(product: product),
                onAdd: _open,
              ),
            ),
          ] else ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () async {
                  if (await UnsavedChangesScope.confirmLeave(context) &&
                      mounted) {
                    setState(() => _editing = false);
                  }
                },
                icon: const Icon(Icons.chevron_left),
                label: Text(l10n.settingsCatalog),
              ),
            ),
            const SizedBox(height: 8),
            if (!services)
              SettingsFrame(
                title: l10n.catalogProductCard,
                child: CatalogProductForm(
                  key: ValueKey(_opened),
                  catalog: catalog,
                  product: _product,
                  currency: widget.currency,
                  onSaved: (saved) {
                    setState(() => _product = saved);
                    widget.onChanged();
                  },
                ),
              )
            else if (serviceId == null)
              SettingsFrame(
                title: l10n.catalogServiceCard,
                child: CatalogServiceForm(
                  key: ValueKey(_opened),
                  catalog: catalog,
                  sheet: null,
                  currency: widget.currency,
                  // Ya existe: desde ahora es su ficha, con lo que solo tiene un
                  // servicio guardado (variantes y precios).
                  onSaved: (saved) {
                    setState(() => _serviceId = saved.id);
                    widget.onChanged();
                  },
                ),
              )
            else ...[
              SettingsCard(
                title: l10n.catalogServiceCard,
                value: ref.watch(serviceSheetProvider(serviceId)),
                onRetry: () => ref.invalidate(serviceSheetProvider(serviceId)),
                builder: (sheet) => CatalogServiceForm(
                  key: ValueKey(_opened),
                  catalog: catalog,
                  sheet: sheet,
                  currency: widget.currency,
                  onSaved: (_) => widget.onChanged(),
                ),
              ),
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.catalogVariantsCard,
                value: ref.watch(serviceSheetProvider(serviceId)),
                onRetry: () => ref.invalidate(serviceSheetProvider(serviceId)),
                builder: (sheet) => CatalogVariantsForm(
                  key: ValueKey('variants-$_opened'),
                  sheet: sheet,
                  currency: widget.currency,
                  onChanged: widget.onChanged,
                ),
              ),
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.catalogPricesCard,
                value: ref.watch(serviceSheetProvider(serviceId)),
                onRetry: () => ref.invalidate(serviceSheetProvider(serviceId)),
                builder: (sheet) => CatalogPricesForm(
                  key: ValueKey('prices-$_opened'),
                  catalog: catalog,
                  sheet: sheet,
                  currency: widget.currency,
                  onChanged: widget.onChanged,
                ),
              ),
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.catalogTimingCard,
                value: ref.watch(serviceSheetProvider(serviceId)),
                onRetry: () => ref.invalidate(serviceSheetProvider(serviceId)),
                builder: (sheet) => CatalogTimingForm(
                  key: ValueKey('timing-$_opened'),
                  sheet: sheet,
                  onChanged: widget.onChanged,
                ),
              ),
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.catalogDepositCard,
                value: ref.watch(serviceSheetProvider(serviceId)),
                onRetry: () => ref.invalidate(serviceSheetProvider(serviceId)),
                builder: (sheet) => CatalogDepositForm(
                  key: ValueKey('deposit-$_opened'),
                  sheet: sheet,
                  currency: widget.currency,
                  onChanged: widget.onChanged,
                ),
              ),
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.catalogResourcesCard,
                value: ref.watch(serviceSheetProvider(serviceId)),
                onRetry: () => ref.invalidate(serviceSheetProvider(serviceId)),
                builder: (sheet) => CatalogResourcesForm(
                  key: ValueKey('resources-$_opened'),
                  catalog: catalog,
                  sheet: sheet,
                  onChanged: widget.onChanged,
                ),
              ),
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.catalogRequiresCard,
                value: ref.watch(serviceSheetProvider(serviceId)),
                onRetry: () => ref.invalidate(serviceSheetProvider(serviceId)),
                builder: (sheet) => CatalogRequirementsForm(
                  key: ValueKey('requirements-$_opened'),
                  sheet: sheet,
                  clinicalRecord: widget.clinicalRecord,
                  clinicalPhotos: widget.clinicalPhotos,
                  onChanged: widget.onChanged,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Una de las dos listas del catálogo, por categorías, con lo que se hace sobre ellas.
class _CatalogList extends ConsumerStatefulWidget {
  const _CatalogList({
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
  final VoidCallback onAdd;

  @override
  ConsumerState<_CatalogList> createState() => _CatalogListState();
}

class _CatalogListState extends ConsumerState<_CatalogList> {
  final _new = TextEditingController();
  final _name = TextEditingController();

  /// La categoría a la que se le está cambiando el nombre.
  String? _renaming;
  bool _busy = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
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
      _renaming = null;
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
    final typedNew = _new.text.trim();
    final typedName = _name.text.trim();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    List<Widget> rows(String categoryId, {required bool offered}) => [
      if (services)
        for (final service in catalog.servicesIn(categoryId, offered: offered))
          _ItemRow(
            name: service.name,
            about: offered ? _about(l10n, service) : null,
            price: moneyText(service.price, widget.currency),
            offered: offered,
            onTap: () => widget.onOpenService(service.id),
          )
      else
        for (final product in catalog.productsIn(categoryId, offered: offered))
          _ItemRow(
            name: product.data.name,
            price: moneyText(product.data.price ?? 0, widget.currency),
            offered: offered,
            onTap: () => widget.onOpenProduct(product),
          ),
    ];

    final stray = [
      if (services)
        for (final service in catalog.strayServices)
          _ItemRow(
            name: service.name,
            price: moneyText(service.price, widget.currency),
            offered: false,
            onTap: () => widget.onOpenService(service.id),
          )
      else
        for (final product in catalog.strayProducts)
          _ItemRow(
            name: product.data.name,
            price: moneyText(product.data.price ?? 0, widget.currency),
            offered: false,
            onTap: () => widget.onOpenProduct(product),
          ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (categories.isEmpty) Text(l10n.catalogNoCategories, style: muted),
        for (final category in categories) ...[
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 2),
            child: _renaming == category.id
                ? Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _name,
                          autofocus: true,
                          onChanged: (_) => setState(() => _failure = null),
                          maxLength: 80,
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
                      FilledButton(
                        onPressed:
                            _busy ||
                                typedName.isEmpty ||
                                typedName == category.name
                            ? null
                            : () => _run(
                                (editor) => editor.renameCategory(
                                  category.id,
                                  typedName,
                                ),
                              ),
                        child: Text(l10n.settingsSave),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Text(category.name, style: text.titleMedium),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _renaming = category.id;
                                _name.text = category.name;
                                _failure = null;
                              }),
                        child: Text(l10n.teamLevelRename),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _run(
                                (editor) => editor.removeCategory(category.id),
                              ),
                        child: Text(l10n.teamLevelRemove),
                      ),
                    ],
                  ),
          ),
          ...rows(category.id, offered: true),
          if (widget.showRetired) ...rows(category.id, offered: false),
          const SizedBox(height: 8),
        ],
        // Lo que ya no se ofrece y se quedó sin categoría: para volver a ofrecerlo hay que
        // darle una.
        if (widget.showRetired && stray.isNotEmpty) ...[
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 6),
            child: Text(l10n.catalogNoCategory, style: text.titleMedium),
          ),
          ...stray,
          const SizedBox(height: 8),
        ],
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        // En una pantalla estrecha el segundo pasa a la línea de abajo.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            OutlinedButton(
              // Todo va en una categoría: sin ninguna no hay dónde ponerlo.
              onPressed: categories.isEmpty ? null : widget.onAdd,
              child: Text(
                services ? l10n.catalogAddService : l10n.catalogAddProduct,
              ),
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
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              width: 320,
              child: TextField(
                controller: _new,
                onChanged: (_) => setState(() => _failure = null),
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.catalogCategoryNew,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: _busy || typedNew.isEmpty
                  ? null
                  : () => _run((editor) async {
                      await editor.addCategory(widget.kind, typedNew);
                      _new.clear();
                    }),
              child: Text(l10n.teamLevelAdd),
            ),
          ],
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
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
  });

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
        padding: const EdgeInsets.fromLTRB(14, 12, 0, 12),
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
            const Icon(Icons.chevron_right, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}
