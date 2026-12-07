import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/amount_text.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/catalog_editor.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/settings_failure.dart';
import 'catalog_category_field.dart';
import 'catalog_tax_field.dart';
import 'save_row.dart';
import 'settings_failure_text.dart';

/// La ficha de un producto de venta: cómo se llama, en qué categoría va y cuánto cuesta.
class CatalogProductForm extends ConsumerStatefulWidget {
  const CatalogProductForm({
    required this.catalog,
    required this.product,
    required this.currency,
    required this.onSaved,
    this.categoryId,
    super.key,
  });

  final Catalog catalog;

  /// El producto que se cambia; `null` si es uno nuevo.
  final ProductItem? product;

  /// La categoría con la que nace uno nuevo, si se añade desde una.
  final String? categoryId;
  final String currency;

  /// Se ha guardado: así ha quedado.
  final void Function(ProductItem saved) onSaved;

  @override
  ConsumerState<CatalogProductForm> createState() => _CatalogProductFormState();
}

class _CatalogProductFormState extends ConsumerState<CatalogProductForm> {
  /// El producto tal como está en el servidor; `null` hasta que se da de alta.
  late ProductItem? _product = widget.product;
  late final _name = TextEditingController(text: _saved?.name ?? '');
  late final _price = TextEditingController(
    text: switch (_saved?.price) {
      final price? => numberText(price),
      null => '',
    },
  );
  // Si su categoría se quitó, hay que elegirle otra: no se parte de una que ya no existe.
  late String? _categoryId = _saved == null
      ? widget.categoryId
      : widget.catalog
            .categoriesOf(CatalogKind.product)
            .any((category) => category.id == _saved?.categoryId)
      ? _saved?.categoryId
      : null;

  /// Su impuesto: el que tiene o, en uno nuevo, el que la plataforma marca.
  late String? _taxId = _saved == null
      ? widget.catalog.preferredTaxId
      : _saved?.taxId;

  /// Se ha tocado algo: hasta entonces no se señala lo que falta.
  bool _touched = false;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  ProductData? get _saved => _product?.data;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  /// Lo escrito, tal como se guardaría.
  ProductData get _typed => ProductData(
    name: _name.text.trim(),
    categoryId: _categoryId,
    price: parseAmount(_price.text),
    taxId: _taxId,
    active: _saved?.active ?? true,
  );

  void _touch(VoidCallback change) => setState(() {
    change();
    _touched = true;
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save(ProductData data) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final editor = ref.read(catalogEditorProvider);
      final product = _product;
      final saved = product == null
          ? await editor.addProduct(data)
          : await editor.saveProduct(product.id, data);
      _product = saved;
      _justSaved = true;
      widget.onSaved(saved);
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
    final saved = _saved;
    final typed = _typed;
    final failure = _failure;
    final categoryGone =
        saved != null &&
        !widget.catalog
            .categoriesOf(CatalogKind.product)
            .any((category) => category.id == saved.categoryId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldNudge(
          child: TextField(
            controller: _name,
            onChanged: (_) => _touch(() {}),
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.catalogName,
              counterText: '',
              errorText: _touched && typed.name.isEmpty
                  ? l10n.catalogNameRequired
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 18),
        CatalogCategoryField(
          catalog: widget.catalog,
          kind: CatalogKind.product,
          selectedId: _categoryId,
          missing: _touched,
          onSelected: (id) => _touch(() => _categoryId = id),
        ),
        const SizedBox(height: 22),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: 240,
            child: FieldNudge(
              child: TextField(
                controller: _price,
                onChanged: (_) => _touch(() {}),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.catalogPrice(currencySymbol(widget.currency)),
                  errorText: _touched && typed.price == null
                      ? l10n.catalogPriceInvalid
                      : null,
                ),
              ),
            ),
          ),
        ),
        CatalogTaxField(
          taxes: widget.catalog.taxes,
          selected: _taxId,
          onChanged: _busy ? null : (id) => _touch(() => _taxId = id),
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            if (saved != null && !saved.active)
              OutlinedButton(
                // Vuelve como está guardado. Si su categoría se quitó, con lo que haya
                // escrito, que es donde se le ha dado otra.
                onPressed: _busy || (categoryGone && !typed.valid)
                    ? null
                    : () => _save(
                        (categoryGone ? typed : saved).withActive(active: true),
                      ),
                child: Text(l10n.catalogOfferAgain),
              )
            else if (saved != null)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                // Deja de venderse como está guardado: lo a medio escribir no cuenta.
                onPressed: _busy
                    ? null
                    : () => _save(saved.withActive(active: false)),
                child: Text(l10n.catalogRetire),
              ),
            Expanded(
              child: SaveRow(
                saved: _justSaved,
                changed: typed != saved && (saved != null || _touched),
                onSave: _busy || !typed.valid || typed == saved
                    ? null
                    : () => _save(typed),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
