import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/base_catalog_editor.dart';
import '../domain/model/base_catalog.dart';
import '../domain/model/center_type.dart';
import '../domain/model/offer_country.dart';
import '../domain/model/offering_failure.dart';
import 'widgets/offered_list_screen.dart';
import 'widgets/offering_failure_text.dart';

/// Un servicio mientras se escribe.
class _ServiceRow {
  _ServiceRow([CatalogService? service])
    : name = TextEditingController(text: service?.name),
      minutes = TextEditingController(text: service?.minutes?.toString());

  final Key key = UniqueKey();
  final TextEditingController name;
  final TextEditingController minutes;

  CatalogService get value => CatalogService(
    name: name.text,
    minutes: int.tryParse(minutes.text.trim()),
  );

  void dispose() {
    name.dispose();
    minutes.dispose();
  }
}

/// Una categoría mientras se escribe, con sus servicios.
class _CategoryBlock {
  _CategoryBlock([CatalogCategory? category])
    : name = TextEditingController(text: category?.name),
      // Una categoría nueva nace con una fila donde escribir su primer servicio.
      services = [
        for (final service
            in category?.services ?? const <CatalogService?>[null])
          _ServiceRow(service),
      ];

  final Key key = UniqueKey();
  final TextEditingController name;
  final List<_ServiceRow> services;

  CatalogCategory get value => CatalogCategory(
    name: name.text,
    services: [for (final service in services) service.value],
  );

  void dispose() {
    name.dispose();
    for (final service in services) {
      service.dispose();
    }
  }
}

/// El catálogo base de un tipo de centro, para escribirlo: categorías, y dentro sus
/// servicios con cuánto suelen durar. Nada llega al servidor hasta «Guardar», que lo
/// sustituye entero.
class BaseCatalogEditorView extends ConsumerStatefulWidget {
  const BaseCatalogEditorView({
    required this.country,
    required this.type,
    required this.catalog,
    required this.onClose,
    super.key,
  });

  final OfferCountry country;
  final CenterType type;

  /// El que tiene ahora; `null` si todavía no tiene ninguno.
  final BaseCatalog? catalog;

  /// Se cierra: al guardar, o al salir.
  final VoidCallback onClose;

  @override
  ConsumerState<BaseCatalogEditorView> createState() =>
      _BaseCatalogEditorViewState();
}

class _BaseCatalogEditorViewState extends ConsumerState<BaseCatalogEditorView> {
  late final List<_CategoryBlock> _categories = [
    for (final category in widget.catalog?.categories ?? const [])
      _CategoryBlock(category),
  ];
  late bool _active = widget.catalog?.active ?? true;

  /// Se ha tocado algo desde que se abrió.
  bool _dirty = false;

  /// Se ha pedido salir con cambios sin guardar, y se está preguntando.
  bool _leaving = false;
  bool _busy = false;
  OfferingFailure? _failure;

  @override
  void initState() {
    super.initState();
    // Sin catálogo todavía, se empieza con una categoría donde escribir.
    if (_categories.isEmpty) {
      _categories.add(_CategoryBlock());
    }
  }

  @override
  void dispose() {
    for (final category in _categories) {
      category.dispose();
    }
    super.dispose();
  }

  BaseCatalog get _draft => BaseCatalog(
    centerType: widget.type.code,
    active: _active,
    categories: [for (final category in _categories) category.value],
  );

  /// Cambia algo del borrador.
  void _change(VoidCallback change) => setState(() {
    change();
    _dirty = true;
    _leaving = false;
  });

  /// Lo sube o lo baja un puesto dentro de su lista.
  void _move<T>(List<T> list, int index, {required bool up}) => _change(
    () => list.insert(up ? index - 1 : index + 1, list.removeAt(index)),
  );

  void _back() {
    if (_dirty) {
      setState(() => _leaving = true);
    } else {
      widget.onClose();
    }
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
      _leaving = false;
    });
    try {
      await ref
          .read(baseCatalogEditorProvider)
          .save(widget.country.code, _draft, typeName: widget.type.data.name);
      widget.onClose();
    } on OfferingFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final draft = _draft;
    final problem = draft.problem;
    // Un catálogo que no existía y sigue sin ningún servicio no es nada que guardar.
    final nothing = widget.catalog == null && draft.cleaned.categories.isEmpty;
    final failure = _failure;

    InputDecoration field(String hint, {String? suffix}) => InputDecoration(
      hintText: hint,
      suffixText: suffix,
      counterText: '',
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );

    Widget arrows<T>(List<T> list, int index) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.offeredUp,
          onPressed: _busy || index == 0
              ? null
              : () => _move(list, index, up: true),
          icon: const Icon(Icons.arrow_upward),
        ),
        IconButton(
          tooltip: l10n.offeredDown,
          onPressed: _busy || index == list.length - 1
              ? null
              : () => _move(list, index, up: false),
          icon: const Icon(Icons.arrow_downward),
        ),
      ],
    );

    Widget remove(String tooltip, VoidCallback onRemove) => IconButton(
      tooltip: tooltip,
      onPressed: _busy ? null : () => _change(onRemove),
      color: AppColors.danger,
      icon: const Icon(Icons.close),
    );

    Widget service(_CategoryBlock category, int index) {
      final row = category.services[index];
      return Padding(
        key: row.key,
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: row.name,
                onChanged: (_) => _change(() {}),
                maxLength: 120,
                decoration: field(l10n.catalogService),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 130,
              child: TextField(
                controller: row.minutes,
                onChanged: (_) => _change(() {}),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 4,
                decoration: field(l10n.catalogMinutes, suffix: l10n.catalogMin),
              ),
            ),
            arrows(category.services, index),
            remove(l10n.catalogRemoveService, () {
              category.services.removeAt(index).dispose();
            }),
          ],
        ),
      );
    }

    Widget category(int index) {
      final block = _categories[index];
      return Padding(
        key: block.key,
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: block.name,
                        onChanged: (_) => _change(() {}),
                        maxLength: 120,
                        style: text.titleMedium,
                        decoration: field(l10n.catalogCategory),
                      ),
                    ),
                    // El hueco de los minutos de las filas de debajo.
                    const SizedBox(width: 138),
                    arrows(_categories, index),
                    remove(l10n.catalogRemoveCategory, () {
                      _categories.removeAt(index).dispose();
                    }),
                  ],
                ),
                for (final (at, _) in block.services.indexed)
                  service(block, at),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () =>
                              _change(() => block.services.add(_ServiceRow())),
                    child: Text(l10n.catalogAddService),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Por dónde se vuelve, de qué catálogo se trata y «Guardar», siempre a la vista.
        Padding(
          padding: const EdgeInsets.fromLTRB(40, 20, 40, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _busy ? null : _back,
                  icon: const Icon(Icons.chevron_left),
                  label: Text(l10n.sectionBaseCatalog),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.type.data.name, style: text.headlineLarge),
                        const SizedBox(height: 4),
                        Text(
                          l10n.baseCatalogEditorAbout(widget.country.name),
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  FilledButton(
                    onPressed: _busy || !_dirty || nothing || problem != null
                        ? null
                        : _save,
                    child: Text(l10n.save),
                  ),
                ],
              ),
              // Qué falta para poder guardar, solo cuando se ha tocado algo.
              if (_dirty && problem != null) ...[
                const SizedBox(height: 8),
                Text(
                  switch (problem) {
                    CatalogProblem.missingName => l10n.catalogMissingName,
                    CatalogProblem.badDuration => l10n.catalogBadDuration,
                    CatalogProblem.repeatedService =>
                      l10n.catalogRepeatedService,
                    CatalogProblem.repeatedCategory =>
                      l10n.catalogRepeatedCategory,
                  },
                  textAlign: TextAlign.end,
                  style: text.bodyMedium?.copyWith(color: AppColors.danger),
                ),
              ],
              if (failure != null) ...[
                const SizedBox(height: 10),
                NoticeBanner(
                  text: offeringFailureText(
                    l10n,
                    failure,
                    nameTaken: l10n.offeredSaveError,
                    fallback: l10n.offeredSaveError,
                  ),
                ),
              ],
              if (_leaving) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.catalogUnsaved,
                        style: text.bodyLarge?.copyWith(color: AppColors.ink),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _leaving = false),
                      child: Text(l10n.catalogKeepEditing),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: widget.onClose,
                      child: Text(l10n.catalogLeave),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(40, 4, 40, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Material(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 14),
                    child: OfferedSwitch(
                      value: _active,
                      hint: l10n.baseCatalogOfferedHint,
                      onChanged: _busy
                          ? null
                          : (on) => _change(() => _active = on),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                for (final (index, _) in _categories.indexed) category(index),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () =>
                              _change(() => _categories.add(_CategoryBlock())),
                    child: Text(l10n.catalogAddCategory),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
