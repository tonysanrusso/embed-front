import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/cash_desk.dart';
import '../../domain/model/cash_failure.dart';
import '../../domain/model/payment_method.dart';
import '../../domain/model/sale.dart';
import '../../domain/model/sale_refund.dart';
import 'cash_failure_text.dart';

/// Devolver parte de una venta cobrada: líneas enteras, con su motivo y cómo vuelve el
/// dinero. Cuánto vuelve en dinero y cuánto como saldo lo reparte el servidor; aquí se dice
/// después cómo ha quedado.
class SaleRefundPanel extends ConsumerStatefulWidget {
  const SaleRefundPanel({
    required this.sale,
    required this.refunded,
    required this.methods,
    required this.onRefunded,
    required this.onClose,
    super.key,
  });

  final Sale sale;

  /// Las líneas que ya se devolvieron: no se ofrecen otra vez.
  final Set<String> refunded;
  final List<PaymentMethod> methods;

  /// Se ha devuelto algo: la venta ya no es la que se veía.
  final VoidCallback onRefunded;

  /// Se sale de la devolución, se haya hecho o no.
  final VoidCallback onClose;

  @override
  ConsumerState<SaleRefundPanel> createState() => _SaleRefundPanelState();
}

class _SaleRefundPanelState extends ConsumerState<SaleRefundPanel> {
  final _reason = TextEditingController();
  final _picked = <String>{};
  String? _methodId;
  bool _toCredit = false;
  bool _busy = false;
  CashFailure? _failure;

  /// Cómo ha quedado, una vez hecha.
  SaleRefund? _done;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _refund() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final done = await ref
          .read(cashDeskProvider)
          .refundLines(
            widget.sale,
            lineIds: [
              for (final line in widget.sale.lines)
                if (_picked.contains(line.id)) line.id,
            ],
            reason: _reason.text,
            refundMethodId: _toCredit ? null : _methodId,
            toCredit: _toCredit,
          );
      _done = done;
      widget.onRefunded();
    } on CashFailure catch (failure) {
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
    final sale = widget.sale;
    final done = _done;
    if (done != null) {
      return _result(l10n, text, done);
    }
    final failure = _failure;
    final left = [
      for (final line in sale.lines)
        if (!widget.refunded.contains(line.id)) line,
    ];
    // Si no se cobró dinero, todo vuelve como saldo: no hay nada que elegir.
    final choosesWay = sale.charged > 0;
    final ready =
        _picked.isNotEmpty &&
        // Todas no: para devolver la venta entera, se anula.
        _picked.length < left.length &&
        _reason.text.trim().isNotEmpty &&
        (!choosesWay || _toCredit || _methodId != null);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.saleRefundAction,
            style: text.headlineMedium?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 16),
          Text(l10n.saleRefundWhat, style: text.labelSmall),
          const SizedBox(height: 10),
          for (final line in left)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              // Con su propio fondo: el del panel taparía la tinta al tocarla.
              child: Material(
                color: AppColors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  side: BorderSide(color: AppColors.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: CheckboxListTile(
                  value: _picked.contains(line.id),
                  onChanged: _busy
                      ? null
                      : (picked) => setState(() {
                          if (picked ?? false) {
                            _picked.add(line.id);
                          } else {
                            _picked.remove(line.id);
                          }
                          _failure = null;
                        }),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Text(line.description, style: text.titleMedium),
                  secondary: Text(
                    moneyText(line.total, sale.currency),
                    style: text.bodyLarge,
                  ),
                ),
              ),
            ),
          if (_picked.isNotEmpty && _picked.length == left.length)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.saleRefundNotAll,
                style: text.bodyMedium?.copyWith(color: AppColors.danger),
              ),
            ),
          const SizedBox(height: 6),
          TextField(
            controller: _reason,
            onChanged: (_) => setState(() => _failure = null),
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.saleVoidReason,
              counterText: '',
            ),
          ),
          if (choosesWay) ...[
            const SizedBox(height: 18),
            Text(l10n.saleRefundWay, style: text.labelSmall),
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
            NoticeBanner(
              text: cashFailureText(
                l10n,
                failure,
                fallback: l10n.saleRefundError,
              ),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _busy || !ready ? null : _refund,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 60),
              backgroundColor: AppColors.danger,
            ),
            child: Text(_busy ? l10n.saleRefunding : l10n.saleRefundConfirm),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy ? null : widget.onClose,
            child: Text(l10n.saleRefundCancel),
          ),
        ],
      ),
    );
  }

  /// Hecha: cuánto ha vuelto en dinero y cuánto ha pasado a saldo a favor.
  Widget _result(AppLocalizations l10n, TextTheme text, SaleRefund done) {
    String money(double amount) => moneyText(amount, done.currency);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.saleRefundDone,
            style: text.headlineMedium?.copyWith(
              fontSize: 24,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 14),
          if (done.moneyRefunded > 0)
            Text(
              l10n.saleRefundMoney(money(done.moneyRefunded)),
              style: text.bodyLarge,
            ),
          if (done.creditAdded > 0)
            Text(
              l10n.saleRefundCredit(money(done.creditAdded)),
              style: text.bodyLarge,
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: widget.onClose,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 64)),
            child: Text(l10n.cashDone),
          ),
        ],
      ),
    );
  }
}
