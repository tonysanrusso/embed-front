import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/money_text.dart';
import '../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../l10n/app_localizations.dart';
import '../application/cash_desk.dart';
import '../application/cash_ports.dart';
import '../domain/model/appointment_ending.dart';
import '../domain/model/cash_failure.dart';
import '../domain/model/deposit.dart';
import 'widgets/cash_failure_text.dart';

/// Qué pasa con el adelanto de una cita que ya no se va a hacer: se canceló, la clienta no
/// se presentó o vino y no se le hizo nada. Si la clienta no ha faltado a su palabra, se
/// decide aquí: saldo a favor o devolverlo en dinero, que solo puede una administradora.
/// Si canceló tarde o no se presentó, se dice lo que ya ha pasado con él según las reglas
/// del centro.
class DepositOutcomeFlow extends ConsumerStatefulWidget {
  const DepositOutcomeFlow({
    required this.appointmentId,
    required this.about,
    required this.ending,
    required this.canRefund,
    required this.onClose,
    super.key,
  });

  final String appointmentId;

  /// De quién era la cita, para la barra superior.
  final String about;

  /// Por qué no se va a hacer la cita: se dice antes de preguntar qué se hace con él.
  final AppointmentEnding ending;

  /// Quien mira puede devolverlo en dinero: solo una administradora.
  final bool canRefund;
  final VoidCallback onClose;

  @override
  ConsumerState<DepositOutcomeFlow> createState() => _DepositOutcomeFlowState();
}

class _DepositOutcomeFlowState extends ConsumerState<DepositOutcomeFlow> {
  /// Con qué método se devuelve, si se devuelve en dinero.
  String? _methodId;
  bool _busy = false;
  CashFailure? _failure;

  /// Cómo ha quedado después de decidirlo aquí.
  Deposit? _resolved;

  Future<void> _resolve(Deposit deposit, {required bool toCredit}) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final resolved = await ref
          .read(cashDeskProvider)
          .resolveDeposit(
            deposit,
            refundMethodId: toCredit ? null : _methodId,
            toCredit: toCredit,
          );
      _resolved = resolved;
    } on CashFailure catch (failure) {
      // Si otra tablet ya lo había decidido, se enseña cómo está.
      if (failure.reason == CashFailureReason.outdated) {
        ref.invalidate(appointmentDepositProvider(widget.appointmentId));
      }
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
    final loading = ref.watch(appointmentDepositProvider(widget.appointmentId));
    final deposit = _resolved ?? loading.value;
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.arrow_back,
            tooltip: l10n.depositBack,
            onPressed: widget.onClose,
            title: l10n.depositTitle,
            about: widget.about,
          ),
          Expanded(
            child: Center(
              child: !loading.hasValue && _resolved == null
                  ? (loading.hasError
                        ? Text(
                            cashFailureText(
                              l10n,
                              loading.error,
                              fallback: l10n.depositLoadError,
                            ),
                            style: text.bodyLarge,
                          )
                        : const CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(40),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: deposit == null
                            ? _settled(l10n, text, l10n.depositNone)
                            : _body(l10n, text, deposit),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l10n, TextTheme text, Deposit deposit) {
    final amount = moneyText(deposit.amount, deposit.currency);
    return switch (deposit.state) {
      DepositState.held => _decide(l10n, text, deposit, amount),
      DepositState.credited => _settled(
        l10n,
        text,
        l10n.depositCredited(amount),
      ),
      DepositState.refunded => _settled(
        l10n,
        text,
        l10n.depositRefunded(amount),
      ),
      DepositState.retained => _settled(
        l10n,
        text,
        l10n.depositRetained(amount),
      ),
      DepositState.applied => _settled(l10n, text, l10n.depositNone),
    };
  }

  /// Ya no hay nada que decidir: se dice cómo ha quedado y se sale.
  Widget _settled(AppLocalizations l10n, TextTheme text, String message) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: text.headlineMedium?.copyWith(fontSize: 26)),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: widget.onClose,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 64)),
            child: Text(l10n.cashDone),
          ),
        ],
      );

  /// Sigue cobrado: saldo a favor o, si quien mira puede, devolverlo en dinero.
  Widget _decide(
    AppLocalizations l10n,
    TextTheme text,
    Deposit deposit,
    String amount,
  ) {
    final failure = _failure;
    final methods = ref.watch(paymentMethodsProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.depositHeld(amount),
          style: text.headlineMedium?.copyWith(fontSize: 30),
        ),
        const SizedBox(height: 10),
        Text(switch (widget.ending) {
          AppointmentEnding.cancelledByClient => l10n.depositAskCancelled,
          AppointmentEnding.cancelledByCenter => l10n.depositAskByCenter,
          AppointmentEnding.noShow => l10n.depositAskNoShow,
          AppointmentEnding.notPerformed => l10n.depositAskNotPerformed,
        }, style: text.bodyLarge?.copyWith(color: AppColors.inkSoft)),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : () => _resolve(deposit, toCredit: true),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 64)),
          child: Text(l10n.depositToCredit),
        ),
        const SizedBox(height: 16),
        if (widget.canRefund)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.depositRefundWith, style: text.labelSmall),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final method in methods)
                      OptionButton(
                        label: method.name,
                        selected: method.id == _methodId,
                        pill: true,
                        onTap: () => setState(() => _methodId = method.id),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: _busy || _methodId == null
                      ? null
                      : () => _resolve(deposit, toCredit: false),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                  ),
                  child: Text(l10n.depositRefund(amount)),
                ),
              ],
            ),
          )
        else
          Text(
            l10n.depositRefundAdminOnly,
            style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
        if (failure != null) ...[
          const SizedBox(height: 16),
          NoticeBanner(
            text: cashFailureText(
              l10n,
              failure,
              fallback: l10n.depositResolveError,
            ),
          ),
        ],
      ],
    );
  }
}
