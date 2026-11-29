import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/sale_content.dart';
import '../../../../core/ui/amount_text.dart';
import 'cash_forms.dart';

/// El descuento sobre el total de la venta: añadirlo, en porcentaje o en importe, o
/// quitarlo. Lo que descuenta lo calcula el servidor.
class SaleDiscountCard extends StatefulWidget {
  const SaleDiscountCard({
    required this.discount,
    required this.currency,
    required this.onSet,
    super.key,
  });

  /// El que tiene la venta, si tiene.
  final SaleDiscount? discount;
  final String currency;

  /// Pone ese descuento, o lo quita con `null`. `null` mientras no se puede tocar.
  final ValueChanged<SaleDiscount?>? onSet;

  @override
  State<SaleDiscountCard> createState() => _SaleDiscountCardState();
}

class _SaleDiscountCardState extends State<SaleDiscountCard> {
  /// Se está escribiendo uno nuevo.
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final discount = widget.discount;
    final onSet = widget.onSet;
    if (discount == null && !_editing) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: onSet == null
              ? null
              : () => setState(() => _editing = true),
          child: Text(l10n.saleDiscountAdd),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: discount != null
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      discount.percent
                          ? l10n.saleDiscountOfPercent(
                              numberText(discount.value),
                            )
                          : l10n.saleDiscountOfAmount(
                              moneyText(discount.value, widget.currency),
                            ),
                      style: text.bodyLarge,
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: onSet == null ? null : () => onSet(null),
                    child: Text(l10n.saleDiscountRemove),
                  ),
                ],
              )
            : DiscountForm(
                onApply: onSet == null
                    ? null
                    : (typed) {
                        onSet(typed);
                        setState(() => _editing = false);
                      },
                onCancel: () => setState(() => _editing = false),
              ),
      ),
    );
  }
}

/// Lo que se escribe para poner un descuento, sobre el total o sobre un servicio: si es
/// un porcentaje o un importe, y cuánto.
class DiscountForm extends StatefulWidget {
  const DiscountForm({
    required this.onApply,
    required this.onCancel,
    this.maxAmount,
    super.key,
  });

  /// El descuento escrito; `null` mientras no se puede aplicar.
  final ValueChanged<SaleDiscount>? onApply;
  final VoidCallback onCancel;

  /// Lo más que puede valer en importe: lo que cuesta aquello que se descuenta. `null`
  /// si eso lo decide solo el servidor.
  final double? maxAmount;

  @override
  State<DiscountForm> createState() => _DiscountFormState();
}

class _DiscountFormState extends State<DiscountForm> {
  final _value = TextEditingController();
  bool _percent = true;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  /// El descuento escrito, o `null` si aún no vale: cero, más del cien por cien, o más
  /// de lo que cuesta.
  SaleDiscount? get _typed {
    final value = parseAmount(_value.text);
    final most = widget.maxAmount;
    if (value == null ||
        value <= 0 ||
        (_percent && value > 100) ||
        (!_percent && most != null && value > most)) {
      return null;
    }
    return _percent ? SaleDiscount.percent(value) : SaleDiscount.amount(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onApply = widget.onApply;
    final typed = _typed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            OptionButton(
              label: l10n.saleDiscountPercent,
              selected: _percent,
              pill: true,
              onTap: () => setState(() => _percent = true),
            ),
            const SizedBox(width: 8),
            OptionButton(
              label: l10n.saleDiscountAmount,
              selected: !_percent,
              pill: true,
              onTap: () => setState(() => _percent = false),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AmountField(
                controller: _value,
                label: l10n.saleDiscountValue,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: widget.onCancel, child: Text(l10n.cancel)),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: onApply == null || typed == null
                  ? null
                  : () => onApply(typed),
              child: Text(l10n.saleDiscountApply),
            ),
          ],
        ),
      ],
    );
  }
}
