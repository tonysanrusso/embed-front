import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/catalog.dart';

/// El impuesto de un servicio o de un producto, a elegir entre los del país del centro.
///
/// Solo se enseña si hay donde elegir: con un único impuesto no se pregunta nada. Lo
/// corriente es dejar el que viene puesto; cambia cuando algo se vende exonerado o
/// inafecto, y de ello dependen la base y el impuesto que salen en el comprobante.
class CatalogTaxField extends StatelessWidget {
  const CatalogTaxField({
    required this.taxes,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<TaxOption> taxes;

  /// El que lleva ahora; `null` si aún no tiene ninguno.
  final String? selected;

  /// `null` mientras no se puede tocar.
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (taxes.length < 2) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final onChanged = this.onChanged;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.catalogTax, style: text.labelSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tax in taxes)
                OptionButton(
                  label: tax.name,
                  selected: tax.id == selected,
                  pill: true,
                  onTap: onChanged == null ? null : () => onChanged(tax.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
