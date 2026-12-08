import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter/services.dart';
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
import 'catalog_phases_editor.dart';
import 'settings_failure_text.dart';

/// Las variantes de un servicio: añadir una, cambiarla o quitarla. Cada cambio se guarda
/// al momento. La que no dice duración o precio hereda los del servicio.
class CatalogVariantsForm extends ConsumerStatefulWidget {
  const CatalogVariantsForm({
    required this.sheet,
    required this.levels,
    required this.currency,
    required this.onChanged,
    super.key,
  });

  final ServiceSheet sheet;

  /// Los niveles de profesional del centro: si los hay, cada variante puede costar
  /// distinto según quién la haga.
  final List<CatalogLevel> levels;
  final String currency;

  /// Han cambiado las variantes del servicio.
  final VoidCallback onChanged;

  @override
  ConsumerState<CatalogVariantsForm> createState() =>
      _CatalogVariantsFormState();
}

class _CatalogVariantsFormState extends ConsumerState<CatalogVariantsForm> {
  /// La posición de una variante nueva, que todavía no está en la lista.
  static const _newVariant = -1;

  final _name = TextEditingController();
  final _minutes = TextEditingController();
  final _price = TextEditingController();

  /// El precio de la variante que se edita en cada nivel, por nivel.
  final _levelPrices = <String, TextEditingController>{};

  /// Las fases propias de la variante que se edita, tal como están escritas.
  List<ServicePhase> _phases = const [];

  /// La variante que se está editando: su posición, o [_newVariant].
  int? _editing;
  bool _busy = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    _minutes.dispose();
    _price.dispose();
    for (final field in _levelPrices.values) {
      field.dispose();
    }
    super.dispose();
  }

  void _edit(int index) => setState(() {
    final variant = index == _newVariant ? null : widget.sheet.variants[index];
    _editing = index;
    _phases = variant?.phases ?? const [];
    _name.text = variant?.name ?? '';
    _minutes.text = variant?.durationMinutes?.toString() ?? '';
    _price.text = switch (variant?.price) {
      final price? => numberText(price),
      null => '',
    };
    for (final level in widget.levels) {
      _levelPrices
          .putIfAbsent(level.id, TextEditingController.new)
          .text = switch (variant?.levelPrices[level.id]) {
        final price? => numberText(price),
        null => '',
      };
    }
    _failure = null;
  });

  Future<void> _save(List<ServiceVariant> variants) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(catalogEditorProvider)
          .saveVariants(widget.sheet.id, variants);
      _editing = null;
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
    final variants = widget.sheet.variants;
    final editing = _editing;
    final failure = _failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    // La que se edita, si va por fases, no cambia aquí lo que dura.
    final old = editing == null || editing == _newVariant
        ? null
        : variants[editing];
    final phased = _phases.isNotEmpty;
    final minutes = _minutes.text.trim();
    final price = _price.text.trim();
    final typed = ServiceVariant(
      id: old?.id,
      name: _name.text.trim(),
      durationMinutes: phased ? null : int.tryParse(minutes),
      price: parseAmount(price),
      phases: _phases,
      // Solo los niveles en los que se ha escrito un precio: el resto cuesta lo que la
      // variante.
      levelPrices: {
        for (final level in widget.levels)
          level.id: ?parseAmount(_levelPrices[level.id]?.text.trim() ?? ''),
      },
    );
    final minutesBad =
        !phased && minutes.isNotEmpty && typed.durationMinutes == null;
    final priceBad = price.isNotEmpty && typed.price == null;
    // Un precio por nivel escrito a medias no se guarda como «sin precio».
    bool levelBad(String levelId) {
      final written = _levelPrices[levelId]?.text.trim() ?? '';
      return written.isNotEmpty && parseAmount(written) == null;
    }

    final canSave =
        !_busy &&
        typed.valid &&
        !minutesBad &&
        !priceBad &&
        !widget.levels.any((level) => levelBad(level.id));

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _name,
                onChanged: (_) => setState(() => _failure = null),
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.catalogVariantName,
                  counterText: '',
                ),
              ),
            ),
            if (!phased) ...[
              const SizedBox(width: 12),
              Expanded(
                child: FieldNudge(
                  child: TextField(
                    controller: _minutes,
                    onChanged: (_) => setState(() => _failure = null),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 4,
                    decoration: InputDecoration(
                      labelText: l10n.catalogDuration,
                      helperText: l10n.catalogVariantSameDuration,
                      counterText: '',
                      errorText:
                          minutesBad || (minutes.isNotEmpty && !typed.valid)
                          ? l10n.catalogDurationInvalid
                          : null,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 12),
            Expanded(
              child: FieldNudge(
                child: TextField(
                  controller: _price,
                  onChanged: (_) => setState(() => _failure = null),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.catalogPrice(
                      currencySymbol(widget.currency),
                    ),
                    helperText: l10n.catalogVariantSamePrice,
                    errorText: priceBad ? l10n.catalogPriceInvalid : null,
                  ),
                ),
              ),
            ),
          ],
        ),
        // Sus fases propias, si esta variante transcurre distinto que el servicio.
        const SizedBox(height: 12),
        CatalogPhasesEditor(
          // Cada variante que se abre empieza con las suyas.
          key: ValueKey(editing),
          initial: old?.phases ?? const [],
          plainLabel: l10n.catalogVariantNoPhases,
          phasedLabel: l10n.catalogVariantOwnPhases,
          enabled: !_busy,
          onChanged: (phases) => setState(() {
            _phases = phases;
            _failure = null;
          }),
        ),
        // Si el centro tiene niveles, esta variante puede costar distinto según quién
        // la haga. En blanco, cuesta lo que la variante.
        if (widget.levels.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(l10n.catalogVariantByLevel, style: text.labelSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final level in widget.levels)
                SizedBox(
                  width: 200,
                  child: FieldNudge(
                    child: TextField(
                      controller: _levelPrices[level.id],
                      onChanged: (_) => setState(() => _failure = null),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: level.name,
                        errorText: levelBad(level.id)
                            ? l10n.catalogPriceInvalid
                            : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _busy ? null : () => setState(() => _editing = null),
              child: Text(l10n.cancel),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: canSave
                  ? () => _save([
                      for (final (index, variant) in variants.indexed)
                        index == editing ? typed : variant,
                      if (editing == _newVariant) typed,
                    ])
                  : null,
              child: Text(l10n.settingsSave),
            ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.catalogVariantsHint, style: muted),
        const SizedBox(height: 6),
        for (final (index, variant) in variants.indexed) ...[
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: editing == index
                ? form
                : Row(
                    spacing: 8,
                    children: [
                      SizedBox(
                        width: 240,
                        child: Text(variant.name, style: text.titleMedium),
                      ),
                      SizedBox(
                        width: 150,
                        child: Text(
                          variant.phased
                              ? l10n.catalogRowPhased
                              : switch (variant.durationMinutes) {
                                  final minutes? => l10n.catalogRowMinutes(
                                    minutes,
                                  ),
                                  null => l10n.catalogVariantInherits,
                                },
                          style: muted,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          switch (variant.price) {
                            final price? => moneyText(price, widget.currency),
                            null => l10n.catalogVariantInherits,
                          },
                          style: variant.price == null
                              ? muted
                              : text.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: _busy ? null : () => _edit(index),
                        child: Text(l10n.teamShiftChange),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _save([
                                for (final (other, kept) in variants.indexed)
                                  if (other != index) kept,
                              ]),
                        child: Text(l10n.teamShiftRemove),
                      ),
                    ],
                  ),
          ),
        ],
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        if (editing == _newVariant)
          form
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: _busy ? null : () => _edit(_newVariant),
              child: Text(l10n.catalogVariantAdd),
            ),
          ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
      ],
    );
  }
}
