import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/amount_text.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/option_tone.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/catalog_editor.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/settings_failure.dart';
import 'catalog_category_field.dart';
import 'catalog_tax_field.dart';
import 'save_row.dart';
import 'settings_failure_text.dart';

/// La ficha de un servicio, para darlo de alta o para cambiar lo esencial: cómo se llama,
/// en qué categoría va, cuánto cuesta, cuánto dura y quién lo hace.
class CatalogServiceForm extends ConsumerStatefulWidget {
  const CatalogServiceForm({
    required this.catalog,
    required this.sheet,
    required this.currency,
    required this.onSaved,
    this.categoryId,
    super.key,
  });

  final Catalog catalog;

  /// El servicio que se cambia; `null` si es uno nuevo.
  final ServiceSheet? sheet;

  /// La categoría con la que nace uno nuevo, si se añade desde una.
  final String? categoryId;
  final String currency;

  /// Se ha guardado: así ha quedado.
  final void Function(ServiceSheet saved) onSaved;

  @override
  ConsumerState<CatalogServiceForm> createState() => _CatalogServiceFormState();
}

class _CatalogServiceFormState extends ConsumerState<CatalogServiceForm> {
  /// El servicio tal como está en el servidor; `null` hasta que se da de alta.
  late ServiceSheet? _sheet = widget.sheet;
  late final _name = TextEditingController(text: _saved?.name ?? '');
  late final _price = TextEditingController(
    text: switch (_saved?.price) {
      final price? => numberText(price),
      null => '',
    },
  );
  late final _minutes = TextEditingController(
    text: _saved?.durationMinutes?.toString() ?? '',
  );
  late final _note = TextEditingController(text: _saved?.note ?? '');
  // Si su categoría se quitó, hay que elegirle otra: no se parte de una que ya no existe.
  late String? _categoryId = _saved == null
      ? widget.categoryId
      : widget.catalog
            .categoriesOf(CatalogKind.service)
            .any((category) => category.id == _saved?.categoryId)
      ? _saved?.categoryId
      : null;
  late final _professionals = {...?_saved?.professionalIds};

  /// Se ha tocado algo: hasta entonces no se señala lo que falta.
  bool _touched = false;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  ServiceBasics? get _saved => _sheet?.basics;

  /// Su impuesto: el que tiene o, en uno nuevo, el que la plataforma marca.
  late String? _taxId = _saved == null
      ? widget.catalog.preferredTaxId
      : _saved?.taxId;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _minutes.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Lo escrito, tal como se guardaría.
  ServiceBasics get _typed => ServiceBasics(
    name: _name.text.trim(),
    categoryId: _categoryId,
    price: parseAmount(_price.text),
    durationMinutes: int.tryParse(_minutes.text.trim()),
    professionalIds: {..._professionals},
    note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    taxId: _taxId,
    active: _saved?.active ?? true,
  );

  void _touch(VoidCallback change) => setState(() {
    change();
    _touched = true;
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save(ServiceBasics basics) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final editor = ref.read(catalogEditorProvider);
      final sheet = _sheet;
      final saved = sheet == null
          ? await editor.addService(basics)
          : await editor.saveService(sheet.id, basics);
      _sheet = saved;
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
    final text = Theme.of(context).textTheme;
    final catalog = widget.catalog;
    final sheet = _sheet;
    final saved = _saved;
    final typed = _typed;
    final failure = _failure;
    // Sus variantes y sus fases se cambian en otra tarjeta: se mira lo último que hay.
    final extras = widget.sheet ?? sheet;
    final needsDuration = extras?.needsDuration ?? true;
    final phased = extras?.phasedMinutes;
    final variants = extras?.variantNames ?? const <String>[];
    final hint = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final categoryGone =
        saved != null &&
        !catalog
            .categoriesOf(CatalogKind.service)
            .any((category) => category.id == saved.categoryId);
    final typedMinutes = typed.durationMinutes;
    // Vacía solo vale si la ponen sus variantes; escrita, de un minuto a un día.
    final durationBad = _minutes.text.trim().isEmpty
        ? needsDuration
        : typedMinutes == null || typedMinutes < 1 || typedMinutes > 1440;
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
          catalog: catalog,
          kind: CatalogKind.service,
          selectedId: _categoryId,
          missing: _touched,
          onSelected: (id) => _touch(() => _categoryId = id),
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 240,
              child: FieldNudge(
                child: TextField(
                  controller: _price,
                  onChanged: (_) => _touch(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.catalogPrice(
                      currencySymbol(widget.currency),
                    ),
                    errorText: _touched && typed.price == null
                        ? l10n.catalogPriceInvalid
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Si va por fases, lo que dura es lo que suman.
            if (phased == null)
              SizedBox(
                width: 240,
                child: FieldNudge(
                  child: TextField(
                    controller: _minutes,
                    onChanged: (_) => _touch(() {}),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 4,
                    decoration: InputDecoration(
                      labelText: l10n.catalogDuration,
                      counterText: '',
                      errorText: _touched && durationBad
                          ? l10n.catalogDurationInvalid
                          : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (phased != null) ...[
          const SizedBox(height: 8),
          Text(l10n.catalogPhased(phased), style: hint),
        ],
        CatalogTaxField(
          taxes: widget.catalog.taxes,
          selected: _taxId,
          onChanged: _busy ? null : (id) => _touch(() => _taxId = id),
        ),
        if (variants.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l10n.catalogVariants(variants.join(' · ')), style: hint),
        ],
        const Divider(height: 36, color: AppColors.mist),
        Text(l10n.catalogWho, style: text.titleMedium),
        const SizedBox(height: 2),
        Text(l10n.catalogWhoHint, style: hint),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final professional in catalog.professionals)
              OptionButton(
                label: professional.name,
                selected: _professionals.contains(professional.id),
                pill: true,
                onTap: () => _touch(() {
                  if (!_professionals.remove(professional.id)) {
                    _professionals.add(professional.id);
                  }
                }),
              ),
          ],
        ),
        // Se puede guardar así, pero nadie podrá reservarlo: que se sepa.
        if (!catalog.professionals.any(
          (professional) => _professionals.contains(professional.id),
        )) ...[
          const SizedBox(height: 10),
          NoticeBanner(text: l10n.catalogWhoNone, blocking: false),
        ],
        const SizedBox(height: 22),
        TextField(
          controller: _note,
          onChanged: (_) => _touch(() {}),
          maxLength: 2000,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.catalogNote,
            counterText: '',
          ),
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
                onPressed:
                    _busy ||
                        (categoryGone &&
                            !typed.valid(needsDuration: needsDuration))
                    ? null
                    : () => _save(
                        (categoryGone ? typed : saved).withActive(active: true),
                      ),
                child: Text(l10n.catalogOfferAgain),
              )
            else if (saved != null)
              TextButton(
                style: OptionTone.danger,
                // Deja de ofrecerse como está guardado: lo a medio escribir no cuenta.
                onPressed: _busy
                    ? null
                    : () => _save(saved.withActive(active: false)),
                child: Text(l10n.catalogRetire),
              ),
            Expanded(
              child: SaveRow(
                saved: _justSaved,
                changed: typed != saved && (saved != null || _touched),
                onSave:
                    _busy ||
                        !typed.valid(needsDuration: needsDuration) ||
                        typed == saved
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
