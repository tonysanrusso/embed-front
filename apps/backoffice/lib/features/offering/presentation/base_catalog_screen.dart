import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/center_types_controller.dart';
import '../application/offering_ports.dart';
import '../domain/model/base_catalog.dart';
import 'base_catalog_editor_view.dart';

/// El catálogo base: los servicios típicos que se le proponen a un centro al empezar,
/// según a qué se dedica. Hay uno por país y tipo de centro; tocar un tipo abre el suyo.
class BaseCatalogScreen extends ConsumerStatefulWidget {
  const BaseCatalogScreen({super.key});

  @override
  ConsumerState<BaseCatalogScreen> createState() => _BaseCatalogScreenState();
}

class _BaseCatalogScreenState extends ConsumerState<BaseCatalogScreen> {
  /// El país elegido; `null` para el primero.
  String? _countryCode;

  /// El tipo de centro cuyo catálogo se está viendo, por su código.
  String? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final countries = ref.watch(offerCountriesProvider);
    final types = ref.watch(centerTypesControllerProvider);
    final country =
        countries.value
            ?.where((country) => country.code == _countryCode)
            .firstOrNull ??
        countries.value?.firstOrNull;
    final catalogs = country == null
        ? null
        : ref.watch(baseCatalogsProvider(country.code));
    final loadedTypes = types.value;
    final loadedCatalogs = catalogs?.value;
    final failed =
        countries.hasError || types.hasError || (catalogs?.hasError ?? false);

    BaseCatalog? catalogOf(String type) => loadedCatalogs
        ?.where((catalog) => catalog.centerType == type)
        .firstOrNull;

    // Los tipos que se ofrecen, y los retirados que tienen catálogo.
    final rows = loadedTypes == null || loadedCatalogs == null
        ? null
        : [
            for (final type in loadedTypes)
              if (type.active || catalogOf(type.code) != null) type,
          ];
    final open = rows?.where((type) => type.code == _open).firstOrNull;

    if (open != null && country != null) {
      return BaseCatalogEditorView(
        key: ValueKey('${country.code}/${open.code}'),
        country: country,
        type: open,
        catalog: catalogOf(open.code),
        onClose: () => setState(() => _open = null),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.sectionBaseCatalog, style: text.headlineLarge),
          const SizedBox(height: 6),
          Text(l10n.baseCatalogAbout, style: muted),
          const SizedBox(height: 18),
          // Con un solo país no hay nada que elegir.
          if ((countries.value?.length ?? 0) > 1) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in countries.value!)
                  OptionButton(
                    pill: true,
                    label: option.name,
                    selected: option.code == country?.code,
                    onTap: () => setState(() => _countryCode = option.code),
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              child: rows != null
                  ? rows.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(l10n.baseCatalogNoTypes, style: muted),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (index, type) in rows.indexed)
                                DecoratedBox(
                                  key: ValueKey(type.code),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: index == 0
                                          ? BorderSide.none
                                          : const BorderSide(
                                              color: AppColors.mist,
                                            ),
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () =>
                                        setState(() => _open = type.code),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              type.data.name,
                                              style: text.titleMedium?.copyWith(
                                                color: type.active
                                                    ? null
                                                    : AppColors.inkMuted,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: switch (catalogOf(
                                              type.code,
                                            )) {
                                              final catalog?
                                                  when catalog.serviceCount >
                                                      0 =>
                                                Text(
                                                  l10n.baseCatalogSummary(
                                                    l10n.baseCatalogServices(
                                                      catalog.serviceCount,
                                                    ),
                                                    l10n.baseCatalogCategories(
                                                      catalog.categories.length,
                                                    ),
                                                  ),
                                                  style: muted,
                                                ),
                                              // Se dice: a quien elija ese tipo no se
                                              // le propondrá nada.
                                              _ => Wrap(
                                                spacing: 8,
                                                runSpacing: 4,
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  StatusTag(
                                                    l10n.baseCatalogNone,
                                                    tone: StatusTone.attention,
                                                  ),
                                                  Text(
                                                    l10n.baseCatalogNoneAbout,
                                                    style: muted,
                                                  ),
                                                ],
                                              ),
                                            },
                                          ),
                                          SizedBox(
                                            width: 130,
                                            child: Align(
                                              alignment: AlignmentDirectional
                                                  .centerStart,
                                              child: !type.active
                                                  ? StatusTag(
                                                      l10n.offeredRetired,
                                                      tone: StatusTone.inactive,
                                                    )
                                                  : catalogOf(type.code)
                                                            ?.active ==
                                                        false
                                                  ? StatusTag(
                                                      l10n.baseCatalogInactive,
                                                      tone: StatusTone.inactive,
                                                    )
                                                  : null,
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right,
                                            color: AppColors.inkMuted,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          )
                  : failed
                  ? Row(
                      children: [
                        Expanded(
                          child: Text(l10n.baseCatalogLoadError, style: muted),
                        ),
                        TextButton(
                          onPressed: () {
                            ref
                              ..invalidate(offerCountriesProvider)
                              ..invalidate(centerTypesControllerProvider);
                            if (country != null) {
                              ref.invalidate(
                                baseCatalogsProvider(country.code),
                              );
                            }
                          },
                          child: Text(l10n.retry),
                        ),
                      ],
                    )
                  : const Padding(
                      padding: EdgeInsets.all(10),
                      child: Center(child: CircularProgressIndicator()),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
