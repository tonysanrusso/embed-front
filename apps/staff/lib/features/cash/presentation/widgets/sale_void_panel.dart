import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/payment_method.dart';
import '../../domain/model/sale.dart';
import 'ticket_text.dart';

/// Anular una venta cobrada: su motivo y cómo vuelve el dinero a la clienta, con un método
/// de pago o como saldo a favor. Si no se cobró dinero (lo cubrieron el adelanto o el
/// saldo), solo hace falta el motivo.
class SaleVoidPanel extends StatefulWidget {
  const SaleVoidPanel({
    required this.sale,
    required this.methods,
    required this.busy,
    required this.failure,
    required this.onVoid,
    required this.onCancel,
    super.key,
  });

  final Sale sale;
  final List<PaymentMethod> methods;
  final bool busy;

  /// Lo que no ha salido al anular, ya escrito; `null` si nada.
  final String? failure;

  /// Anula con ese motivo; el dinero vuelve con ese método o, si [toCredit], queda como
  /// saldo a favor.
  final void Function(String reason, String? methodId, bool toCredit) onVoid;
  final VoidCallback onCancel;

  @override
  State<SaleVoidPanel> createState() => _SaleVoidPanelState();
}

class _SaleVoidPanelState extends State<SaleVoidPanel> {
  final _reason = TextEditingController();

  /// Con qué método vuelve el dinero; `null` si aún no se ha elegido o va a saldo.
  String? _methodId;
  bool _toCredit = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sale = widget.sale;
    final failure = widget.failure;
    final refunds = sale.charged > 0;
    final ready =
        _reason.text.trim().isNotEmpty &&
        (!refunds || _toCredit || _methodId != null);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.saleVoidAction,
            style: text.headlineMedium?.copyWith(fontSize: 24),
          ),
          // Cuál se anula, para no equivocarse con otra de la misma clienta.
          if (sale.number case final number?) ...[
            const SizedBox(height: 6),
            Text(
              l10n.saleVoidWhich(
                ticketText(number),
                sale.lines.map((line) => line.description).join(', '),
                moneyText(sale.total, sale.currency),
              ),
              style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _reason,
            onChanged: (_) => setState(() {}),
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.saleVoidReason,
              counterText: '',
            ),
          ),
          if (refunds) ...[
            const SizedBox(height: 18),
            Text(
              l10n.saleVoidRefund(moneyText(sale.charged, sale.currency)),
              style: text.labelSmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final method in widget.methods)
                  OptionButton(
                    label: method.name,
                    selected: !_toCredit && method.id == _methodId,
                    pill: true,
                    onTap: () => setState(() {
                      _methodId = method.id;
                      _toCredit = false;
                    }),
                  ),
                // Solo una clienta con ficha puede quedarse con saldo a favor.
                if (sale.clientId != null)
                  OptionButton(
                    label: l10n.saleVoidToCredit,
                    selected: _toCredit,
                    pill: true,
                    onTap: () => setState(() {
                      _toCredit = true;
                      _methodId = null;
                    }),
                  ),
              ],
            ),
          ],
          if (failure != null) ...[
            const SizedBox(height: 16),
            Text(
              failure,
              style: text.bodyMedium?.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: widget.busy || !ready
                ? null
                : () => widget.onVoid(_reason.text, _methodId, _toCredit),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 60),
              backgroundColor: AppColors.danger,
            ),
            child: Text(widget.busy ? l10n.saleVoiding : l10n.saleVoidAction),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: widget.busy ? null : widget.onCancel,
            child: Text(l10n.saleVoidCancel),
          ),
        ],
      ),
    );
  }
}
