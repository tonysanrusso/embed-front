import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/amount_text.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/setup_editor.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/center_setup.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// Elegir del catálogo base: los servicios que el centro hace, con su precio, y quién los
/// hace. Sin decir quién, se crearían servicios que nadie puede reservar.
class BaseCatalogForm extends ConsumerStatefulWidget {
  const BaseCatalogForm({
    required this.services,
    required this.catalog,
    required this.currency,
    required this.onAdopted,
    super.key,
  });

  /// Lo que la plataforma propone, en su orden.
  final List<BaseService> services;

  /// El catálogo del centro: lo que ya tiene y quién atiende.
  final Catalog catalog;
  final String currency;

  /// Se han creado esos servicios.
  final ValueChanged<int> onAdopted;

  @override
  ConsumerState<BaseCatalogForm> createState() => _BaseCatalogFormState();
}

class _BaseCatalogFormState extends ConsumerState<BaseCatalogForm> {
  /// El precio escrito de cada servicio marcado.
  final _prices = <String, TextEditingController>{};

  /// De entrada los hacen todas: es lo habitual en un centro que empieza.
  late final Set<String> _professionals = {
    for (final professional in widget.catalog.professionals) professional.id,
  };
  bool _busy = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    for (final controller in _prices.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Los nombres que el centro ya tiene: adoptarlos otra vez no crearía nada.
  late final Set<String> _owned = {
    for (final service in widget.catalog.services)
      service.name.trim().toLowerCase(),
  };

  bool _has(BaseService service) =>
      _owned.contains(service.name.trim().toLowerCase());

  void _toggle(BaseService service, bool chosen) => setState(() {
    if (chosen) {
      _prices[service.id] = TextEditingController();
    } else {
      _prices.remove(service.id)?.dispose();
    }
    _failure = null;
  });

  BaseCatalogChoice get _choice => BaseCatalogChoice(
    prices: {
      for (final MapEntry(key: id, value: controller) in _prices.entries)
        id: parseAmount(controller.text),
    },
    professionalIds: _professionals,
  );

  Future<void> _adopt() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final created = await ref.read(setupEditorProvider).adopt(_choice);
      widget.onAdopted(created);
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
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final failure = _failure;
    final choice = _choice;
    final categories = <String>[];
    for (final service in widget.services) {
      if (!categories.contains(service.category)) {
        categories.add(service.category);
      }
    }

    return SettingsFrame(
      title: l10n.baseCatalogCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.baseCatalogHint, style: muted),
          for (final category in categories) ...[
            const SizedBox(height: 14),
            Text(category, style: text.labelLarge),
            const SizedBox(height: 4),
            for (final service in widget.services)
              if (service.category == category) ...[
                const Divider(height: 1, color: AppColors.line),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _prices.containsKey(service.id),
                        onChanged: _busy || _has(service)
                            ? null
                            : (chosen) => _toggle(service, chosen ?? false),
                      ),
                      Expanded(
                        child: Text(
                          service.name,
                          style: text.bodyLarge?.copyWith(
                            color: _has(service)
                                ? AppColors.inkMuted
                                : AppColors.ink,
                          ),
                        ),
                      ),
                      Text(
                        _has(service)
                            ? l10n.baseCatalogOwned
                            : l10n.baseCatalogMinutes(service.durationMinutes),
                        style: muted,
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 140,
                        child: switch (_prices[service.id]) {
                          final controller? => TextField(
                            controller: controller,
                            enabled: !_busy,
                            onChanged: (_) => setState(() {}),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: l10n.baseCatalogPrice,
                              suffixText: currencySymbol(widget.currency),
                            ),
                          ),
                          null => const SizedBox(),
                        },
                      ),
                    ],
                  ),
                ),
              ],
          ],
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 12),
          Text(l10n.baseCatalogWho, style: text.titleMedium),
          const SizedBox(height: 8),
          if (widget.catalog.professionals.isEmpty)
            Text(l10n.baseCatalogNoTeam, style: muted)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final professional in widget.catalog.professionals)
                  OptionButton(
                    label: professional.name,
                    selected: _professionals.contains(professional.id),
                    pill: true,
                    onTap: _busy
                        ? null
                        : () => setState(() {
                            if (!_professionals.remove(professional.id)) {
                              _professionals.add(professional.id);
                            }
                          }),
                  ),
              ],
            ),
          if (widget.catalog.professionals.isNotEmpty &&
              _professionals.isEmpty) ...[
            const SizedBox(height: 10),
            NoticeBanner(text: l10n.baseCatalogNobody, blocking: false),
          ],
          if (failure != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: settingsFailureText(l10n, failure)),
          ],
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              onPressed: _busy || !choice.valid ? null : _adopt,
              child: Text(l10n.baseCatalogAdopt(choice.prices.length)),
            ),
          ),
        ],
      ),
    );
  }
}
