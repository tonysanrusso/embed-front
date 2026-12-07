import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/catalog.dart';
import 'catalog_deposit_form.dart';
import 'catalog_prices_form.dart';
import 'catalog_requirements_form.dart';
import 'catalog_resources_form.dart';
import 'catalog_service_form.dart';
import 'catalog_summary_text.dart';
import 'catalog_timing_form.dart';
import 'catalog_variants_form.dart';
import 'settings_card.dart';

/// Lo que un servicio tiene además de lo esencial. Cada parte se guarda por separado.
enum _Part { variants, prices, timing, deposit, resources, requirements }

/// La ficha de un servicio: arriba lo esencial y, debajo, lo demás plegado, con lo que
/// tiene puesto cada parte a la vista. Se abre solo lo que se va a cambiar.
class CatalogServiceSheet extends ConsumerStatefulWidget {
  const CatalogServiceSheet({
    required this.catalog,
    required this.serviceId,
    required this.currency,
    required this.clinicalRecord,
    required this.clinicalPhotos,
    required this.onCreated,
    required this.onChanged,
    this.categoryId,
    super.key,
  });

  final Catalog catalog;

  /// El servicio de la ficha; `null` si es uno nuevo, que todavía no se ha guardado.
  final String? serviceId;

  /// La categoría con la que nace uno nuevo, si se añade desde una.
  final String? categoryId;
  final String currency;

  /// Lo que el centro lleva: sin ficha clínica un servicio no pide documentos, y sin
  /// fotos clínicas no pide fotos.
  final bool clinicalRecord;
  final bool clinicalPhotos;

  /// El servicio nuevo ya existe: desde ahora la ficha es la suya.
  final void Function(String id) onCreated;

  /// Ha cambiado el catálogo: quien lo tenga leído tiene que volver a leerlo.
  final VoidCallback onChanged;

  @override
  ConsumerState<CatalogServiceSheet> createState() =>
      _CatalogServiceSheetState();
}

class _CatalogServiceSheetState extends ConsumerState<CatalogServiceSheet> {
  /// Las partes que están abiertas.
  final _open = <_Part>{};

  /// Las que se han abierto alguna vez: al cerrarlas conservan lo que tuvieran escrito.
  final _built = <_Part>{};

  void _toggle(_Part part) => setState(() {
    if (!_open.remove(part)) {
      _open.add(part);
      _built.add(part);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final catalog = widget.catalog;
    final serviceId = widget.serviceId;
    if (serviceId == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.catalogNewService, style: text.headlineMedium),
          const SizedBox(height: 16),
          SettingsFrame(
            title: l10n.catalogBasicsCard,
            child: CatalogServiceForm(
              catalog: catalog,
              sheet: null,
              categoryId: widget.categoryId,
              currency: widget.currency,
              onSaved: (saved) {
                widget.onCreated(saved.id);
                widget.onChanged();
              },
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              l10n.catalogMoreHint,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ),
        ],
      );
    }

    final loaded = ref.watch(serviceSheetProvider(serviceId));
    final sheet = loaded.hasValue ? loaded.requireValue : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sheet != null) ...[
          Row(
            children: [
              Flexible(
                child: Text(
                  sheet.basics.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.headlineMedium,
                ),
              ),
              if (!sheet.basics.active) ...[
                const SizedBox(width: 14),
                StatusTag(l10n.catalogRetired, tone: StatusTone.inactive),
              ],
            ],
          ),
          const SizedBox(height: 16),
        ],
        SettingsCard(
          title: l10n.catalogBasicsCard,
          value: loaded,
          onRetry: () => ref.invalidate(serviceSheetProvider(serviceId)),
          builder: (sheet) => CatalogServiceForm(
            catalog: catalog,
            sheet: sheet,
            currency: widget.currency,
            onSaved: (_) => widget.onChanged(),
          ),
        ),
        if (sheet != null) ...[
          const SizedBox(height: 14),
          Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final part in _Part.values) ...[
                  if (part != _Part.values.first)
                    const Divider(
                      height: 1,
                      indent: 22,
                      endIndent: 22,
                      color: AppColors.mist,
                    ),
                  _PartTile(
                    title: _title(l10n, part),
                    summary: _summary(l10n, part, sheet),
                    open: _open.contains(part),
                    onToggle: () => _toggle(part),
                    child: _built.contains(part) ? _form(part, sheet) : null,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _title(AppLocalizations l10n, _Part part) => switch (part) {
    _Part.variants => l10n.catalogVariantsSection,
    _Part.prices => l10n.catalogPricesSection,
    _Part.timing => l10n.catalogTimingSection,
    _Part.deposit => l10n.catalogDepositSection,
    _Part.resources => l10n.catalogResourcesSection,
    _Part.requirements => l10n.catalogRequiresSection,
  };

  String _summary(AppLocalizations l10n, _Part part, ServiceSheet sheet) =>
      switch (part) {
        _Part.variants => variantsSummary(l10n, sheet),
        _Part.prices => pricesSummary(l10n, sheet),
        _Part.timing => timingSummary(l10n, sheet),
        _Part.deposit => depositSummary(l10n, sheet, widget.currency),
        _Part.resources => resourcesSummary(l10n, sheet, widget.catalog),
        _Part.requirements => requirementsSummary(
          l10n,
          sheet,
          clinicalRecord: widget.clinicalRecord,
          clinicalPhotos: widget.clinicalPhotos,
        ),
      };

  Widget _form(_Part part, ServiceSheet sheet) => switch (part) {
    _Part.variants => CatalogVariantsForm(
      sheet: sheet,
      levels: widget.catalog.levels,
      currency: widget.currency,
      onChanged: widget.onChanged,
    ),
    _Part.prices => CatalogPricesForm(
      catalog: widget.catalog,
      sheet: sheet,
      currency: widget.currency,
      onChanged: widget.onChanged,
    ),
    _Part.timing => CatalogTimingForm(
      sheet: sheet,
      onChanged: widget.onChanged,
    ),
    _Part.deposit => CatalogDepositForm(
      sheet: sheet,
      currency: widget.currency,
      onChanged: widget.onChanged,
    ),
    _Part.resources => CatalogResourcesForm(
      catalog: widget.catalog,
      sheet: sheet,
      onChanged: widget.onChanged,
    ),
    _Part.requirements => CatalogRequirementsForm(
      sheet: sheet,
      clinicalRecord: widget.clinicalRecord,
      clinicalPhotos: widget.clinicalPhotos,
      onChanged: widget.onChanged,
    ),
  };
}

/// Una parte de la ficha: cerrada dice lo que tiene puesto; abierta enseña su formulario.
class _PartTile extends StatelessWidget {
  const _PartTile({
    required this.title,
    required this.summary,
    required this.open,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final String summary;
  final bool open;
  final VoidCallback onToggle;

  /// Su formulario; `null` mientras no se haya abierto nunca.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final child = this.child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: open,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 16, 18),
              child: Row(
                children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(width: 20),
                  Expanded(
                    child: open
                        ? const SizedBox.shrink()
                        : Text(
                            summary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    open ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.inkMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        // Cerrada sigue montada: lo que tuviera a medio escribir no se pierde, y Ajustes
        // lo sigue contando como un cambio sin guardar.
        if (child != null)
          Offstage(
            offstage: !open,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
              child: child,
            ),
          ),
      ],
    );
  }
}
