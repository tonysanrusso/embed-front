import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/unsaved_changes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/catalog.dart';
import 'catalog_list.dart';
import 'catalog_product_form.dart';
import 'catalog_service_sheet.dart';
import 'settings_card.dart';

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

  /// La categoría con la que nace lo nuevo, si se añade desde una.
  String? _categoryId;

  /// Cada ficha que se abre empieza de cero.
  int _opened = 0;
  bool _showRetired = false;

  void _open({String? serviceId, ProductItem? product, String? categoryId}) =>
      setState(() {
        _editing = true;
        _serviceId = serviceId;
        _product = product;
        _categoryId = categoryId;
        _opened++;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loaded = ref.watch(catalogProvider);
    final catalog = loaded.hasValue ? loaded.requireValue : null;
    final services = _kind == CatalogKind.service;
    final product = _product;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_editing || catalog == null) ...[
            ConstrainedBox(
              // Mide lo mismo con el botón que sin él: la lista no salta al aparecer.
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.settingsCatalog,
                      style: text.headlineMedium,
                    ),
                  ),
                  // Con el catálogo vacío, la lista ya dice por dónde se empieza.
                  if (catalog != null &&
                      (catalog.categoriesOf(_kind).isNotEmpty ||
                          catalog.total(_kind) > 0))
                    FilledButton.icon(
                      onPressed: _open,
                      icon: const Icon(Icons.add, size: 20),
                      label: Text(
                        services
                            ? l10n.catalogNewService
                            : l10n.catalogNewProduct,
                      ),
                    ),
                ],
              ),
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
            const SizedBox(height: 18),
            if (catalog == null)
              SettingsCard(
                value: loaded,
                onRetry: () => ref.invalidate(catalogProvider),
                builder: (_) => const SizedBox.shrink(),
              )
            else
              CatalogList(
                key: ValueKey(_kind),
                catalog: catalog,
                kind: _kind,
                currency: widget.currency,
                showRetired: _showRetired,
                onToggleRetired: () =>
                    setState(() => _showRetired = !_showRetired),
                onOpenService: (id) => _open(serviceId: id),
                onOpenProduct: (product) => _open(product: product),
                onAdd: ({categoryId}) => _open(categoryId: categoryId),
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
            if (services)
              CatalogServiceSheet(
                key: ValueKey(_opened),
                catalog: catalog,
                serviceId: _serviceId,
                categoryId: _categoryId,
                currency: widget.currency,
                clinicalRecord: widget.clinicalRecord,
                clinicalPhotos: widget.clinicalPhotos,
                // Ya existe: desde ahora es su ficha, con lo que solo tiene un servicio
                // guardado (variantes, precios, tiempos…).
                onCreated: (id) => setState(() => _serviceId = id),
                onChanged: widget.onChanged,
              )
            else ...[
              Row(
                children: [
                  Flexible(
                    child: Text(
                      product?.data.name ?? l10n.catalogNewProduct,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineMedium,
                    ),
                  ),
                  if (product != null && !product.data.active) ...[
                    const SizedBox(width: 14),
                    StatusTag(l10n.catalogRetired, tone: StatusTone.inactive),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              SettingsFrame(
                title: l10n.catalogBasicsCard,
                child: CatalogProductForm(
                  key: ValueKey(_opened),
                  catalog: catalog,
                  product: product,
                  categoryId: _categoryId,
                  currency: widget.currency,
                  onSaved: (saved) {
                    setState(() => _product = saved);
                    widget.onChanged();
                  },
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
