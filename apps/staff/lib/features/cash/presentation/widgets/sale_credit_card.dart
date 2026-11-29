import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/amount_text.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/sale.dart';
import 'cash_forms.dart';

/// El saldo a favor de la clienta en una venta: usarlo todo, que es un toque, usar solo
/// una parte, o dejar de usarlo. No se enseña si no tiene saldo que quepa en la venta.
class SaleCreditCard extends StatefulWidget {
  const SaleCreditCard({required this.sale, required this.onUse, super.key});

  final Sale sale;

  /// Usa ese importe, o cero para dejar de usarlo; `null` mientras no se puede tocar.
  final ValueChanged<double>? onUse;

  @override
  State<SaleCreditCard> createState() => _SaleCreditCardState();
}

class _SaleCreditCardState extends State<SaleCreditCard> {
  final _amount = TextEditingController();

  /// Se está escribiendo cuánto usar.
  bool _editing = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _edit() => setState(() {
    final applied = widget.sale.creditApplied;
    // Si ya se usa una parte, se parte de ella.
    _amount.text = applied > 0 ? numberText(applied) : '';
    _editing = true;
  });

  void _use(double amount) {
    widget.onUse?.call(amount);
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sale = widget.sale;
    final using = sale.creditApplied > 0;
    final usable = sale.usableCredit;
    final canUse = widget.onUse != null;
    if (!using && usable <= 0) {
      return const SizedBox.shrink();
    }
    final available = l10n.saleCreditAvailable(
      moneyText(sale.availableCredit, sale.currency),
    );
    final typed = parseAmount(_amount.text);
    final fits = typed != null && sale.creditFits(typed);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: _editing
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    // Lo que cabe solo se dice si es menos que lo que tiene.
                    usable < sale.availableCredit
                        ? '$available. ${l10n.saleCreditFits(moneyText(usable, sale.currency))}'
                        : available,
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 200,
                        child: AmountField(
                          controller: _amount,
                          label: l10n.saleCreditAmount,
                          onChanged: (_) => setState(() {}),
                          // Solo cuando lo escrito es un importe que no cabe.
                          errorText: typed != null && typed > 0 && !fits
                              ? l10n.saleCreditTooMuch(
                                  moneyText(usable, sale.currency),
                                )
                              : null,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setState(() => _editing = false),
                        child: Text(l10n.cancel),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: canUse && fits ? () => _use(typed) : null,
                        child: Text(
                          fits
                              ? l10n.saleCreditUseAmount(
                                  moneyText(typed, sale.currency),
                                )
                              : l10n.saleCreditUsePart,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: Text(
                      using
                          ? l10n.saleCreditUsing(
                              moneyText(sale.creditApplied, sale.currency),
                            )
                          : available,
                      style: text.bodyLarge,
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: canUse ? _edit : null,
                    child: Text(
                      using ? l10n.saleCreditChange : l10n.saleCreditPart,
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: canUse ? () => _use(using ? 0 : usable) : null,
                    child: Text(
                      using ? l10n.saleCreditDrop : l10n.saleCreditUse,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
