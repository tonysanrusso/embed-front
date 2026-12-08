import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/cash_desk.dart';
import '../../domain/model/cash_failure.dart';
import '../../domain/model/cash_session.dart';
import '../../../../core/ui/amount_text.dart';
import 'cash_failure_text.dart';

/// Un campo para escribir un importe, con el teclado de números.
class AmountField extends StatelessWidget {
  const AmountField({
    required this.controller,
    required this.label,
    required this.onChanged,
    this.helperText,
    this.errorText,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;
  final String? helperText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return FieldNudge(
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(fontSize: 20),
        decoration: InputDecoration(
          labelText: label,
          helperText: helperText,
          errorText: errorText,
        ),
      ),
    );
  }
}

/// La caja está cerrada: se abre con el efectivo que hay de fondo.
class OpenCashView extends ConsumerStatefulWidget {
  const OpenCashView({super.key});

  @override
  ConsumerState<OpenCashView> createState() => _OpenCashViewState();
}

class _OpenCashViewState extends ConsumerState<OpenCashView> {
  final _float = TextEditingController();
  bool _busy = false;
  CashFailure? _failure;

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  Future<void> _open(double openingFloat) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(cashDeskProvider).open(openingFloat);
    } on CashFailure catch (failure) {
      // Si otra tablet ya la abrió, basta con ponerse al día: está abierta.
      if (failure.reason == CashFailureReason.alreadyOpen) {
        ref.read(cashDeskProvider).refresh();
      }
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final openingFloat = parseAmount(_float.text);
    final failure = _failure;
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.cashClosedTitle,
              style: text.headlineMedium?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.cashClosedBody,
              style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
            ),
            const SizedBox(height: 20),
            AmountField(
              controller: _float,
              label: l10n.cashOpeningFloat,
              onChanged: (_) => setState(() {}),
            ),
            if (failure != null) ...[
              const SizedBox(height: 14),
              NoticeBanner(
                text: cashFailureText(
                  l10n,
                  failure,
                  fallback: l10n.cashOpenError,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy || openingFloat == null
                  ? null
                  : () => _open(openingFloat),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 64)),
              child: Text(l10n.cashOpen),
            ),
          ],
        ),
      ),
    );
  }
}

/// Anotar una entrada o una salida de efectivo que no es una venta: un cambio, un pago a
/// un proveedor, un retiro. Siempre con su motivo.
class CashMovementView extends ConsumerStatefulWidget {
  const CashMovementView({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  ConsumerState<CashMovementView> createState() => _CashMovementViewState();
}

class _CashMovementViewState extends ConsumerState<CashMovementView> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  bool _incoming = false;
  bool _busy = false;
  CashFailure? _failure;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _save(double amount) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(cashDeskProvider)
          .addMovement(
            incoming: _incoming,
            amount: amount,
            reason: _reason.text,
          );
      if (mounted) {
        widget.onClose();
      }
    } on CashFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = parseAmount(_amount.text);
    final failure = _failure;
    final ready =
        amount != null && amount > 0 && _reason.text.trim().isNotEmpty;
    return _CashFrame(
      title: l10n.cashMovementTitle,
      onClose: widget.onClose,
      children: [
        Wrap(
          spacing: 8,
          children: [
            OptionButton(
              label: l10n.cashMovementOut,
              selected: !_incoming,
              pill: true,
              onTap: () => setState(() => _incoming = false),
            ),
            OptionButton(
              label: l10n.cashMovementIn,
              selected: _incoming,
              pill: true,
              onTap: () => setState(() => _incoming = true),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AmountField(
          controller: _amount,
          label: l10n.cashAmount,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _reason,
          onChanged: (_) => setState(() {}),
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.cashMovementReason,
            counterText: '',
          ),
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(
            text: cashFailureText(l10n, failure, fallback: l10n.cashSaveError),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _busy || !ready ? null : () => _save(amount),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 64)),
          child: Text(l10n.cashMovementSave),
        ),
      ],
    );
  }
}

/// Cerrar la caja: se cuenta el efectivo y se compara con lo que debería haber. Lo que
/// sobre o falte queda apuntado; no se ajusta nada.
class CloseCashView extends ConsumerStatefulWidget {
  const CloseCashView({
    required this.session,
    required this.onClose,
    super.key,
  });

  final CashSession session;
  final VoidCallback onClose;

  @override
  ConsumerState<CloseCashView> createState() => _CloseCashViewState();
}

class _CloseCashViewState extends ConsumerState<CloseCashView> {
  final _counted = TextEditingController();
  bool _busy = false;
  CashFailure? _failure;

  /// Cómo ha quedado, una vez cerrada.
  CashClosing? _closing;

  @override
  void dispose() {
    _counted.dispose();
    super.dispose();
  }

  Future<void> _close(double countedCash) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final closing = await ref
          .read(cashDeskProvider)
          .close(countedCash: countedCash);
      if (mounted) {
        setState(() => _closing = closing);
      }
    } on CashFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = widget.session;
    final closing = _closing;
    if (closing != null) {
      final difference = closing.difference;
      return _CashFrame(
        title: l10n.cashClosedDone,
        onClose: widget.onClose,
        children: [
          _Line(
            label: l10n.cashExpected,
            value: moneyText(closing.expectedCash, closing.currency),
          ),
          _Line(
            label: l10n.cashCounted,
            value: moneyText(closing.countedCash, closing.currency),
          ),
          const SizedBox(height: 8),
          Text(
            difference == 0
                ? l10n.cashBalanced
                : difference > 0
                ? l10n.cashOver(moneyText(difference, closing.currency))
                : l10n.cashShort(moneyText(-difference, closing.currency)),
            // Los mismos colores que en las cajas anteriores: faltar es lo grave.
            style: text.titleMedium?.copyWith(
              color: difference == 0
                  ? AppColors.success
                  : difference > 0
                  ? AppColors.warning
                  : AppColors.danger,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: widget.onClose,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 64)),
            child: Text(l10n.cashDone),
          ),
        ],
      );
    }
    final counted = parseAmount(_counted.text);
    final failure = _failure;
    return _CashFrame(
      title: l10n.cashCloseTitle,
      onClose: widget.onClose,
      children: [
        Text(
          l10n.cashCloseBody,
          style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
        ),
        const SizedBox(height: 16),
        // De dónde sale lo que debería haber: si no cuadra, aquí se ve por qué sin salir a
        // las cajas anteriores. Lo que no ha habido no se enseña.
        for (final (label, amount, sign) in [
          (l10n.historyFloat, session.openingFloat, ''),
          (l10n.cashBreakdownCharged, session.breakdown.charged, '+ '),
          if (session.breakdown.movedIn > 0)
            (l10n.cashBreakdownIn, session.breakdown.movedIn, '+ '),
          if (session.breakdown.movedOut > 0)
            (l10n.cashBreakdownOut, session.breakdown.movedOut, '− '),
          if (session.breakdown.refunded > 0)
            (l10n.cashBreakdownRefunded, session.breakdown.refunded, '− '),
        ])
          _Line(
            label: label,
            value: '$sign${moneyText(amount, session.currency)}',
            quiet: true,
          ),
        const Divider(height: 18, color: AppColors.line),
        _Line(
          label: l10n.cashExpected,
          value: moneyText(session.expectedCash, session.currency),
        ),
        const SizedBox(height: 12),
        AmountField(
          controller: _counted,
          label: l10n.cashCounted,
          onChanged: (_) => setState(() {}),
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(
            text: cashFailureText(l10n, failure, fallback: l10n.cashSaveError),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _busy || counted == null ? null : () => _close(counted),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 64)),
          child: Text(l10n.cashCloseConfirm),
        ),
      ],
    );
  }
}

/// Una etiqueta y su importe, en una línea.
class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.quiet = false});

  final String label;
  final String value;

  /// Una partida de las que suman la cifra de debajo: se lee, pero no compite con ella.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
            ),
          ),
          Text(
            value,
            style: quiet
                ? text.bodyLarge?.copyWith(color: AppColors.inkSoft)
                : text.titleMedium,
          ),
        ],
      ),
    );
  }
}

/// El marco de lo que se hace con la caja a pantalla completa: cómo salir, su título y su
/// contenido en una columna estrecha, que se desliza con el teclado.
class _CashFrame extends StatelessWidget {
  const _CashFrame({
    required this.title,
    required this.onClose,
    required this.children,
  });

  final String title;
  final VoidCallback onClose;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.close,
            tooltip: l10n.cashBack,
            onPressed: onClose,
            title: title,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
