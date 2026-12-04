import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../core/ui/clock_text.dart';
import '../../../core/ui/money_text.dart';
import '../../../l10n/app_localizations.dart';
import '../application/cash_desk.dart';
import '../application/cash_ports.dart';
import '../domain/model/cash_failure.dart';
import '../domain/model/cash_session.dart';
import '../domain/model/pending_charge.dart';
import '../domain/model/sale_origin.dart';
import 'deposit_outcome_flow.dart';
import 'widgets/cash_failure_text.dart';
import 'widgets/cash_forms.dart';
import 'widgets/cash_history_view.dart';
import 'widgets/pending_documents_view.dart';
import 'widgets/sale_flow.dart';
import 'widgets/session_sales_view.dart';

/// La caja: cerrada, ofrece abrirla; abierta, enseña lo que hay por cobrar y lo que debería
/// haber en el cajón, y desde ahí se cobra, se anotan entradas y salidas y se cierra.
class CashScreen extends ConsumerStatefulWidget {
  const CashScreen({
    required this.active,
    required this.walkInLabel,
    required this.onPaid,
    required this.canVoid,
    super.key,
  });

  /// La pantalla está a la vista: al volver a ella se pone al día.
  final bool active;

  /// Cómo se llama a una clienta de paso, que no tiene nombre.
  final String walkInLabel;

  /// Se ha cobrado una cita: el resto de la app tiene que enterarse.
  final VoidCallback onPaid;

  /// Quien mira puede anular ventas: solo una administradora.
  final bool canVoid;

  @override
  ConsumerState<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends ConsumerState<CashScreen> {
  /// La venta que se está cobrando, y de quién es; `null` si ninguna.
  ({SaleOrigin origin, String about})? _charging;

  /// La cita cancelada cuyo adelanto se está decidiendo.
  ({String appointmentId, String about})? _deciding;

  /// Se está abriendo una venta rápida.
  bool _opening = false;

  /// Se está anotando una entrada o una salida de efectivo.
  bool _moving = false;

  /// Se están viendo los comprobantes que esperan su número.
  bool _documents = false;

  /// La caja cuyas ventas se están viendo: la abierta o una anterior. `null` si ninguna.
  String? _salesOf;

  /// Se están viendo las cajas anteriores.
  bool _history = false;

  /// La caja que se está cerrando, tal como estaba al empezar: su pantalla sigue a la
  /// vista después de cerrarla, para enseñar cómo ha quedado.
  CashSession? _closing;

  @override
  void didUpdateWidget(CashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Mientras se estaba en otra sección ha podido terminar un servicio o cobrarse algo
    // desde otra tablet.
    if (!oldWidget.active && widget.active) {
      Future.microtask(() {
        if (mounted) {
          ref.read(cashDeskProvider).refresh();
          // Y puede haber dado de alta productos en Ajustes.
          ref.invalidate(productsProvider);
        }
      });
    }
  }

  /// Abre una venta rápida, vacía, y pasa a cobrarla.
  Future<void> _quickSale() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _opening = true);
    try {
      final origin = await ref.read(cashDeskProvider).openQuickSale();
      if (mounted) {
        setState(() {
          _charging = (origin: origin, about: l10n.cashQuickSale);
        });
      }
    } on CashFailure catch (failure) {
      // Si la caja se cerró desde otra tablet, se ve al ponerla al día.
      ref.read(cashDeskProvider).refresh();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            cashFailureText(l10n, failure, fallback: l10n.cashQuickSaleError),
          ),
        ),
      );
    }
    if (mounted) {
      setState(() => _opening = false);
    }
  }

  /// Se sale de una venta ya cobrada: el resto de la app se entera.
  void _paid() {
    setState(() => _charging = null);
    widget.onPaid();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(cashSessionProvider);
    final open = session.value;
    final charging = _charging;
    final closing = _closing;
    final salesOf = _salesOf;
    return ColoredBox(
      color: AppColors.stone,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 36, 40, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.sectionCash,
                        style: text.headlineMedium?.copyWith(fontSize: 32),
                      ),
                    ),
                    // Esté abierta o cerrada, las anteriores se pueden consultar.
                    TextButton(
                      onPressed: () => setState(() => _history = true),
                      child: Text(l10n.cashHistory),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // El estado en la etiqueta; desde cuándo, al lado.
                if (open != null)
                  Row(
                    children: [
                      StatusTag(l10n.statusOpen, tone: StatusTone.active),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          open.openedToday
                              ? l10n.cashOpenSince(
                                  clockText(
                                    open.openedAt.hour * 60 +
                                        open.openedAt.minute,
                                  ),
                                )
                              // Abierta desde otro día, sin cerrar: se dice de cuál.
                              : l10n.cashOpenSinceDay(
                                  DateFormat.MMMEd(
                                    Localizations.localeOf(context)
                                        .toLanguageTag(),
                                  ).format(open.openedAt),
                                  clockText(
                                    open.openedAt.hour * 60 +
                                        open.openedAt.minute,
                                  ),
                                ),
                          style: text.bodyLarge?.copyWith(
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 22),
                Expanded(
                  child: !session.hasValue
                      ? Center(
                          child: session.hasError
                              ? _LoadError(
                                  message: cashFailureText(
                                    l10n,
                                    session.error,
                                    fallback: l10n.cashLoadError,
                                  ),
                                  onRetry: ref.read(cashDeskProvider).refresh,
                                )
                              : const CircularProgressIndicator(),
                        )
                      : open == null
                      ? const OpenCashView()
                      : _open(l10n, text, open),
                ),
              ],
            ),
          ),
          if (_history)
            Positioned.fill(
              child: CashHistoryView(
                onSales: (sessionId) => setState(() => _salesOf = sessionId),
                onClose: () => setState(() => _history = false),
              ),
            ),
          // Debajo del cobro: al cerrar una venta abierta desde aquí, se vuelve a la lista.
          if (salesOf != null)
            Positioned.fill(
              child: SessionSalesView(
                sessionId: salesOf,
                walkInLabel: widget.walkInLabel,
                onOpen: (sale, about) => setState(() {
                  _charging = (
                    origin: SaleOrigin.sold(sale.id, sale.kind),
                    about: about,
                  );
                }),
                onClose: () => setState(() => _salesOf = null),
              ),
            ),
          if (charging != null)
            Positioned.fill(
              child: SaleFlow(
                key: ValueKey(charging.origin),
                origin: charging.origin,
                about: charging.about,
                canVoid: widget.canVoid,
                onClose: () {
                  setState(() => _charging = null);
                  // Una venta rápida sin cobrar se descarta, y la caja se pone al día.
                  ref.read(cashDeskProvider).leave(charging.origin);
                },
                onPaid: _paid,
              ),
            ),
          if (_deciding case final deciding?)
            Positioned.fill(
              child: DepositOutcomeFlow(
                key: ValueKey(deciding.appointmentId),
                appointmentId: deciding.appointmentId,
                about: deciding.about,
                // Devolver dinero, como anular una venta, es cosa de administración.
                canRefund: widget.canVoid,
                onClose: () => setState(() => _deciding = null),
              ),
            ),
          if (_documents)
            Positioned.fill(
              child: PendingDocumentsView(
                onClose: () => setState(() => _documents = false),
              ),
            ),
          if (_moving)
            Positioned.fill(
              child: CashMovementView(
                onClose: () => setState(() => _moving = false),
              ),
            ),
          if (closing != null)
            Positioned.fill(
              child: CloseCashView(
                session: closing,
                onClose: () => setState(() => _closing = null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _open(AppLocalizations l10n, TextTheme text, CashSession session) {
    final pending = ref.watch(pendingChargesProvider);
    final charges = pending.value;
    final documents = ref.watch(pendingDocumentsProvider).value?.length ?? 0;
    // Solo cuando se sabe que no hay ninguno: mientras carga, o si falla, se deja intentar.
    final noProducts = ref.watch(productsProvider).value?.isEmpty ?? false;
    // Si no se pueden traer, la Caja sigue siendo lo de siempre.
    final deposits = ref.watch(undecidedDepositsProvider).value ?? const [];
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              Text(l10n.cashPending, style: text.labelSmall),
              const SizedBox(height: 10),
              if (charges == null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: pending.hasError
                      ? Text(l10n.cashPendingError, style: text.bodyLarge)
                      : const Align(
                          alignment: Alignment.centerLeft,
                          child: CircularProgressIndicator(),
                        ),
                )
              else if (charges.isEmpty)
                Text(
                  l10n.cashNothingPending,
                  style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
                ),
              for (final charge in charges ?? const <PendingCharge>[])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ChargeRow(
                    charge: charge,
                    name: charge.clientName ?? widget.walkInLabel,
                    currency: session.currency,
                    onCharge: () => setState(() {
                      _charging = (
                        origin: SaleOrigin.appointment(charge.appointmentId),
                        about: charge.clientName ?? widget.walkInLabel,
                      );
                    }),
                  ),
                ),
              // Los adelantos de citas canceladas que nadie ha decidido todavía.
              if (deposits.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(l10n.cashDepositsUndecided, style: text.labelSmall),
                const SizedBox(height: 10),
              ],
              for (final deposit in deposits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _DepositRow(
                    name: deposit.clientName,
                    detail: l10n.cashDepositOf(
                      DateFormat.MMMEd(locale).format(deposit.appointmentAt),
                      moneyText(deposit.amount, deposit.currency),
                    ),
                    onDecide: () => setState(() {
                      _deciding = (
                        appointmentId: deposit.appointmentId,
                        about: deposit.clientName,
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 28),
        SizedBox(
          width: 340,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              Text(l10n.cashInDrawer, style: text.labelSmall),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moneyText(session.expectedCash, session.currency),
                      style: text.headlineMedium?.copyWith(fontSize: 30),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.cashExpectedWithFloat(
                        moneyText(session.openingFloat, session.currency),
                      ),
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                    for (final method in session.byMethod)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                method.name,
                                style: text.bodyMedium?.copyWith(
                                  color: AppColors.inkSoft,
                                ),
                              ),
                            ),
                            Text(
                              moneyText(method.net, session.currency),
                              style: text.titleMedium,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _opening || noProducts ? null : _quickSale,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                child: Text(l10n.cashQuickSale),
              ),
              // Una venta rápida solo lleva productos: sin ninguno no habría qué cobrar.
              if (noProducts)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Text(
                    l10n.cashQuickSaleNoProducts,
                    style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                  ),
                ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => setState(() => _salesOf = session.id),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                child: Text(l10n.cashSales),
              ),
              // Solo mientras quede alguno por anotar.
              if (documents > 0) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => setState(() => _documents = true),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  child: Text(l10n.cashDocuments(documents)),
                ),
              ],
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => setState(() => _moving = true),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                child: Text(l10n.cashMovementAction),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => setState(() => _closing = session),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                child: Text(l10n.cashCloseAction),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// El adelanto de una cita cancelada, a la espera de que se decida qué pasa con él.
class _DepositRow extends StatelessWidget {
  const _DepositRow({
    required this.name,
    required this.detail,
    required this.onDecide,
  });

  final String name;
  final String detail;
  final VoidCallback onDecide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: text.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusTag(
                      l10n.cashDepositPending,
                      tone: StatusTone.attention,
                    ),
                    Text(
                      detail,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: onDecide,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(l10n.cashDepositDecide),
          ),
        ],
      ),
    );
  }
}

/// Una cita por cobrar: a qué hora, de quién, cómo va y cuánto queda.
class _ChargeRow extends StatelessWidget {
  const _ChargeRow({
    required this.charge,
    required this.name,
    required this.currency,
    required this.onCharge,
  });

  final PendingCharge charge;
  final String name;
  final String currency;
  final VoidCallback onCharge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              clockText(charge.startMinute),
              style: text.headlineMedium?.copyWith(fontSize: 19),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: text.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Si no es de hoy, lo primero que hay que saber es de qué día.
                    if (!charge.today)
                      Text(
                        DateFormat.MMMEd(
                          Localizations.localeOf(context).toLanguageTag(),
                        ).format(charge.startsAt),
                        style: muted,
                      ),
                    charge.allFinished
                        ? StatusTag(
                            l10n.cashAllFinished,
                            tone: StatusTone.positive,
                          )
                        : StatusTag(
                            l10n.cashStillOpen,
                            tone: StatusTone.active,
                          ),
                    if (charge.depositPaid > 0)
                      Text(
                        l10n.cashDepositPaid(
                          moneyText(charge.depositPaid, currency),
                        ),
                        style: muted,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            moneyText(charge.due, currency),
            style: text.headlineMedium?.copyWith(fontSize: 20),
          ),
          const SizedBox(width: 16),
          FilledButton(
            onPressed: onCharge,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(l10n.cashCharge),
          ),
        ],
      ),
    );
  }
}

/// La caja no se ha podido cargar, con cómo volver a intentarlo.
class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}
