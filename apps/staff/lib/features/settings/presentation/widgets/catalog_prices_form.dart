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
import 'save_row.dart';
import 'settings_failure_text.dart';

/// El precio de un servicio según quién lo hace: otro para un nivel o para una persona
/// concreta. Vacío, vale el del servicio.
class CatalogPricesForm extends ConsumerStatefulWidget {
  const CatalogPricesForm({
    required this.catalog,
    required this.sheet,
    required this.currency,
    required this.onChanged,
    super.key,
  });

  final Catalog catalog;
  final ServiceSheet sheet;
  final String currency;

  /// Han cambiado los precios del servicio.
  final VoidCallback onChanged;

  @override
  ConsumerState<CatalogPricesForm> createState() => _CatalogPricesFormState();
}

class _CatalogPricesFormState extends ConsumerState<CatalogPricesForm> {
  /// Lo escrito para cada nivel y para cada persona, por su identificador. Los campos
  /// nacen al enseñarse: quién lo hace puede cambiar mientras la ficha está abierta.
  final _levels = <String, TextEditingController>{};
  final _people = <String, TextEditingController>{};
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    for (final controller in [..._levels.values, ..._people.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _field(
    Map<String, TextEditingController> fields,
    String id,
    double? saved,
  ) => fields.putIfAbsent(
    id,
    () => TextEditingController(text: saved == null ? '' : numberText(saved)),
  );

  /// Lo guardado con lo escrito encima; `null` si algo de lo escrito no es un precio.
  /// Lo que no tiene campo (un nivel que ya no se usa, alguien que ya no lo hace) se
  /// conserva.
  Map<String, double>? _typed(
    Map<String, double> saved,
    Map<String, TextEditingController> fields,
    Iterable<String> shown,
  ) {
    final typed = {...saved};
    for (final id in shown) {
      final text = fields[id]?.text.trim() ?? '';
      if (text.isEmpty) {
        typed.remove(id);
        continue;
      }
      final price = parseAmount(text);
      if (price == null) {
        return null;
      }
      typed[id] = price;
    }
    return typed;
  }

  static bool _same(Map<String, double> a, Map<String, double> b) =>
      a.length == b.length &&
      a.entries.every((entry) => b[entry.key] == entry.value);

  Future<void> _save(
    Map<String, double> levels,
    Map<String, double> people,
  ) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(catalogEditorProvider)
          .savePrices(
            widget.sheet.id,
            levelPrices: levels,
            professionalPrices: people,
          );
      _justSaved = true;
      widget.onChanged();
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
    final sheet = widget.sheet;
    final levels = widget.catalog.levels;
    final people = [
      for (final professional in widget.catalog.professionals)
        if (sheet.basics.professionalIds.contains(professional.id))
          professional,
    ];
    final typedLevels = _typed(sheet.levelPrices, _levels, [
      for (final level in levels) level.id,
    ]);
    final typedPeople = _typed(sheet.professionalPrices, _people, [
      for (final person in people) person.id,
    ]);
    final failure = _failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final base = moneyText(sheet.basics.price ?? 0, widget.currency);

    Widget row(
      String name,
      Map<String, TextEditingController> fields,
      String id,
      double? saved,
    ) {
      final controller = _field(fields, id, saved);
      final written = controller.text.trim();
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(child: Text(name, style: text.bodyLarge)),
            SizedBox(
              width: 260,
              child: FieldNudge(
                child: TextField(
                  controller: controller,
                  onChanged: (_) => setState(() {
                    _failure = null;
                    _justSaved = false;
                  }),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.catalogPricesBase(base),
                    errorText:
                        written.isNotEmpty && parseAmount(written) == null
                        ? l10n.catalogPriceInvalid
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.catalogPricesHint, style: muted),
        if (levels.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(l10n.catalogPricesByLevel, style: text.titleMedium),
          for (final level in levels)
            row(level.name, _levels, level.id, sheet.levelPrices[level.id]),
        ],
        const SizedBox(height: 12),
        Text(l10n.catalogPricesByPerson, style: text.titleMedium),
        if (people.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l10n.catalogPricesNoOne, style: muted),
          ),
        for (final person in people)
          row(
            person.name,
            _people,
            person.id,
            sheet.professionalPrices[person.id],
          ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 14),
        SaveRow(
          saved: _justSaved,
          changed:
              typedLevels == null ||
              typedPeople == null ||
              !_same(typedLevels, sheet.levelPrices) ||
              !_same(typedPeople, sheet.professionalPrices),
          onSave:
              _busy ||
                  typedLevels == null ||
                  typedPeople == null ||
                  (_same(typedLevels, sheet.levelPrices) &&
                      _same(typedPeople, sheet.professionalPrices))
              ? null
              : () => _save(typedLevels, typedPeople),
        ),
      ],
    );
  }
}
