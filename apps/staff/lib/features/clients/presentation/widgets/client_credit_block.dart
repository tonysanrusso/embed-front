import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/amount_text.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/client_editor.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/client_credit.dart';
import '../../domain/model/clients_failure.dart';
import 'clients_failure_text.dart';

/// El saldo a favor de una clienta: cuánto tiene, de dónde vino cada parte y en qué se
/// gastó. Una administradora puede devolvérselo en dinero, entero o en parte.
class ClientCreditBlock extends ConsumerStatefulWidget {
  const ClientCreditBlock({
    required this.clientId,
    required this.credit,
    required this.currency,
    required this.canRefund,
    super.key,
  });

  final String clientId;
  final ClientCredit credit;
  final String currency;

  /// Quien mira puede devolverlo en dinero: solo una administradora.
  final bool canRefund;

  @override
  ConsumerState<ClientCreditBlock> createState() => _ClientCreditBlockState();
}

class _ClientCreditBlockState extends ConsumerState<ClientCreditBlock> {
  final _amount = TextEditingController();

  /// Se está devolviendo saldo.
  bool _refunding = false;
  String? _methodId;
  bool _busy = false;
  ClientsFailure? _failure;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String _origin(AppLocalizations l10n, CreditOrigin origin) =>
      switch (origin) {
        CreditOrigin.deposit => l10n.creditFromDeposit,
        CreditOrigin.unperformedService => l10n.creditFromUnperformed,
        CreditOrigin.saleVoid => l10n.creditFromVoid,
        CreditOrigin.saleUse => l10n.creditUsed,
        CreditOrigin.cashRefund => l10n.creditRefunded,
        CreditOrigin.expiry => l10n.creditExpired,
      };

  Future<void> _refund(double amount, String methodId) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(clientEditorProvider)
          .refundCredit(widget.clientId, amount: amount, methodId: methodId);
      _refunding = false;
      _amount.clear();
      _methodId = null;
    } on ClientsFailure catch (failure) {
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
    final credit = widget.credit;
    String money(double amount) => moneyText(amount, widget.currency);
    final failure = _failure;
    final amount = parseAmount(_amount.text);
    final methodId = _methodId;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          credit.balance > 0 ? money(credit.balance) : l10n.clientNoCredit,
          style: credit.balance > 0
              ? text.headlineMedium?.copyWith(fontSize: 28)
              : text.bodyLarge,
        ),
        for (final movement in credit.movements)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  // Con el mismo formato que las fechas del resto de la ficha.
                  child: Text(
                    DateFormat.yMMMd(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(movement.at),
                    style: muted,
                  ),
                ),
                Expanded(
                  child: Text(
                    _origin(l10n, movement.origin),
                    style: text.bodyMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${movement.amount < 0 ? '−' : '+'} ${money(movement.amount.abs())}',
                  style: text.titleMedium?.copyWith(
                    color: movement.amount < 0 ? null : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        if (widget.canRefund && credit.balance > 0) ...[
          const SizedBox(height: 12),
          if (!_refunding)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: () => setState(() {
                  _refunding = true;
                  // Lo normal es devolverlo entero.
                  _amount.text = numberText(credit.balance);
                }),
                child: Text(l10n.creditRefundAction),
              ),
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 160,
                  child: FieldNudge(
                    child: TextField(
                      controller: _amount,
                      onChanged: (_) => setState(() => _failure = null),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.creditRefundAmount,
                        errorText: amount != null && amount > credit.balance
                            ? l10n.creditRefundTooMuch
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final method
                          in ref.watch(creditRefundMethodsProvider).value ??
                              const <RefundMethod>[])
                        OptionButton(
                          label: method.name,
                          selected: method.id == methodId,
                          pill: true,
                          onTap: () => setState(() => _methodId = method.id),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (failure != null) ...[
              const SizedBox(height: 12),
              NoticeBanner(
                text: clientsFailureText(
                  l10n,
                  failure,
                  fallback: l10n.creditRefundError,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _refunding = false;
                          _failure = null;
                        }),
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed:
                      _busy ||
                          amount == null ||
                          amount <= 0 ||
                          amount > credit.balance ||
                          methodId == null
                      ? null
                      : () => _refund(amount, methodId),
                  child: Text(l10n.creditRefundConfirm),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
