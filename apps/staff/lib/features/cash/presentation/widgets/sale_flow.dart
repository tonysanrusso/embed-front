import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/printing/ticket_printing.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/cash_desk.dart';
import '../../application/cash_ports.dart';
import '../../domain/model/cash_failure.dart';
import '../../domain/model/payment_method.dart';
import '../../domain/model/product.dart';
import '../../domain/model/sale.dart';
import '../../domain/model/sale_content.dart';
import '../../domain/model/sale_document.dart';
import '../../domain/model/sale_origin.dart';
import '../../domain/model/ticket_printer.dart';
import 'cash_failure_text.dart';
import 'sale_detail.dart';
import 'sale_credit_card.dart';
import 'sale_discount_card.dart';
import 'sale_document_form.dart';
import 'sale_extras.dart';
import 'sale_paid_panel.dart';
import 'sale_payment_form.dart';
import 'sale_refund_panel.dart';
import 'sale_void_panel.dart';

/// Lo que se estaba haciendo cuando algo no salió.
enum _Step {
  paying,
  credit,
  discount,
  approval,
  products,
  voiding,
  extra,
  client,
}

/// Cobrar una cita. A la izquierda, lo que se cobra tal como lo calcula el servidor, su
/// descuento, el saldo a favor de la clienta y el comprobante; a la derecha, cómo paga:
/// con un método o repartido entre varios. Si el descuento pasa del límite del centro,
/// antes de cobrar lo aprueba una administradora con su PIN.
class SaleFlow extends ConsumerStatefulWidget {
  const SaleFlow({
    required this.origin,
    required this.about,
    required this.onClose,
    required this.onPaid,
    this.canVoid = false,
    super.key,
  });

  /// La cita cuya venta se cobra, o la venta rápida.
  final SaleOrigin origin;

  /// De quién es la cita, para la barra superior.
  final String about;
  final VoidCallback onClose;

  /// Se sale del cobro con la venta ya cobrada.
  final VoidCallback onPaid;

  /// Quien mira puede anular una venta cobrada: solo una administradora.
  final bool canVoid;

  @override
  ConsumerState<SaleFlow> createState() => _SaleFlowState();
}

class _SaleFlowState extends ConsumerState<SaleFlow> {
  final _payment = SalePaymentForm();
  final _document = SaleDocumentForm();
  final _pin = TextEditingController();

  bool _busy = false;

  /// La venta tal como quedó al cobrarla; `null` mientras no se cobra aquí.
  Sale? _paid;

  /// Se está viendo el ticket.
  bool _ticket = false;

  /// El ticket se está imprimiendo.
  bool _printing = false;

  /// Por qué no ha salido el ticket la última vez que se mandó imprimir: un `CashFailure`
  /// si no se consiguió, o un `TicketNotPrinted` si no llegó a la impresora.
  Exception? _notPrinted;

  /// Se está anulando la venta cobrada.
  bool _voiding = false;

  /// Se está devolviendo parte de la venta cobrada.
  bool _refunding = false;

  /// Lo que no ha salido, y en qué paso.
  ({CashFailure failure, _Step step})? _failed;

  /// Las líneas de la venta que ya se devolvieron. Una venta que aún se está cobrando no
  /// puede tener ninguna.
  Set<String> _refundedOf(Sale sale) => sale.open
      ? const {}
      : ref.watch(refundedLinesProvider(sale.id)).value ?? const {};

  /// Vuelve a pedir la venta ya cobrada: tras una devolución, lo que queda cobrado de ella
  /// no es lo que se veía.
  Future<void> _reloadPaid() async {
    try {
      final fresh = await ref.refresh(saleProvider(widget.origin).future);
      if (mounted) {
        setState(() => _paid = fresh);
      }
    } on CashFailure {
      // Sin poder releerla se sigue viendo como estaba; al volver a abrirla se pone al día.
    }
  }

  @override
  void initState() {
    super.initState();
    // Lo que ya se sabe de la clienta llega escrito en el comprobante.
    ref.listenManual(buyerHintsProvider(widget.origin), (_, hints) {
      final known = hints.value;
      if (known != null) {
        _document.prefill(known);
      }
    });
    _payment.addListener(_edited);
    _document.addListener(_edited);
  }

  @override
  void dispose() {
    _payment.dispose();
    _document.dispose();
    _pin.dispose();
    super.dispose();
  }

  /// Al tocar algo, lo que había fallado deja de enseñarse.
  void _edited() => setState(() => _failed = null);

  Future<void> _run(_Step step, Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _failed = null;
    });
    try {
      await action();
    } on CashFailure catch (failure) {
      // Si ya no estaba como se veía, se enseña cómo está ahora.
      if (failure.reason == CashFailureReason.outdated) {
        ref.invalidate(saleProvider(widget.origin));
      }
      _failed = (failure: failure, step: step);
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _useCredit(Sale sale, double amount) => _run(
    _Step.credit,
    () => ref.read(cashDeskProvider).useCredit(widget.origin, sale, amount),
  );

  Future<void> _setProduct(Sale sale, String productId, double quantity) =>
      _run(
        _Step.products,
        () => ref
            .read(cashDeskProvider)
            .setProduct(widget.origin, sale, productId, quantity),
      );

  Future<void> _addExtra(
    Sale sale,
    String serviceId,
    String? variantId,
    String professionalId,
  ) => _run(
    _Step.extra,
    () => ref
        .read(cashDeskProvider)
        .addExtraService(
          widget.origin,
          sale.id,
          serviceId: serviceId,
          variantId: variantId,
          professionalId: professionalId,
        ),
  );

  Future<void> _assignClient(Sale sale, String? clientId) => _run(
    _Step.client,
    () => ref
        .read(cashDeskProvider)
        .assignClient(widget.origin, sale.id, clientId),
  );

  Future<void> _setDiscount(Sale sale, SaleDiscount? discount) {
    // Un PIN a medio escribir era para el descuento de antes.
    _pin.clear();
    return _run(
      _Step.discount,
      () =>
          ref.read(cashDeskProvider).setDiscount(widget.origin, sale, discount),
    );
  }

  Future<void> _approve(Sale sale) {
    // El PIN vale para un intento: salga bien o mal, no se queda escrito.
    final pin = _pin.text;
    _pin.clear();
    return _run(
      _Step.approval,
      () =>
          ref.read(cashDeskProvider).approveDiscount(widget.origin, sale, pin),
    );
  }

  Future<void> _pay(Sale sale, List<PaymentMethod> methods) =>
      _run(_Step.paying, () async {
        final paid = await ref
            .read(cashDeskProvider)
            .pay(
              sale.id,
              // Si lo ya pagado y el saldo a favor lo cubren todo, no hay nada que pagar.
              sale.balanceDue > 0
                  ? _payment.payments(sale.balanceDue, methods) ?? const []
                  : const [],
              document: _document
                  .chosen(ref.read(documentOptionsProvider).value, sale.total)
                  .document,
            );
        // No se sale sola: se queda a la vista, con el vuelto y su ticket.
        _paid = paid;
        // Si el centro lo ha puesto así, el ticket sale solo, sin pedirlo.
        final printer = ref.read(ticketPrinterProvider).value;
        if (mounted && printer != null && printer.printOnCharge) {
          unawaited(_print(paid, printer));
        }
      });

  /// Por qué no ha salido el ticket la última vez, ya en palabras; `null` si no ha fallado.
  String? _printFailureText(AppLocalizations l10n) => switch (_notPrinted) {
    null => null,
    final CashFailure failure => cashFailureText(
      l10n,
      failure,
      fallback: l10n.saleTicketPrintError,
    ),
    _ => l10n.saleTicketPrintError,
  };

  Future<void> _print(Sale sale, TicketPrinter printer) async {
    setState(() {
      _printing = true;
      _notPrinted = null;
    });
    try {
      await ref.read(cashDeskProvider).printTicket(sale.id, printer);
    } on CashFailure catch (failure) {
      _notPrinted = failure;
    } on TicketNotPrinted catch (failure) {
      _notPrinted = failure;
    }
    if (mounted) {
      setState(() => _printing = false);
    }
  }

  Future<void> _void(
    Sale sale,
    String reason,
    String? methodId,
    bool toCredit,
  ) => _run(_Step.voiding, () async {
    await ref
        .read(cashDeskProvider)
        .voidSale(
          widget.origin,
          sale,
          reason: reason,
          refundMethodId: methodId,
          toCredit: toCredit,
        );
    // La venta cobrada que se veía ya no vale: se enseña como ha quedado, y lo que se
    // dijo de imprimir su ticket era del de antes.
    _paid = null;
    _voiding = false;
    _notPrinted = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sale = ref.watch(saleProvider(widget.origin));
    final methods = ref.watch(paymentMethodsProvider).value ?? const [];
    final options = ref.watch(documentOptionsProvider).value;
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    // La impresora de tickets se lee desde el principio: al cobrar hay que saber ya si el
    // ticket sale solo.
    ref.watch(ticketPrinterProvider);
    final loaded = _paid ?? sale.value;
    // Mientras la venta se pone al día no se toca: lo que se ve puede no ser lo último.
    final busy = _busy || sale.isLoading;
    return Material(
      color: AppColors.stone,
      child: Stack(
        children: [
          _frame(l10n, text, sale, loaded, methods, options, products, busy),
          if (_ticket && loaded != null)
            Positioned.fill(
              child: SaleTicketView(
                saleId: loaded.id,
                onClose: () => setState(() => _ticket = false),
              ),
            ),
        ],
      ),
    );
  }

  Widget _frame(
    AppLocalizations l10n,
    TextTheme text,
    AsyncValue<Sale> sale,
    Sale? loaded,
    List<PaymentMethod> methods,
    DocumentOptions? options,
    List<Product> products,
    bool busy,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FlowTopBar(
          icon: Icons.arrow_back,
          tooltip: l10n.cashBack,
          // Con la venta ya cobrada no se sale «sin cobrar».
          onPressed: loaded != null && !loaded.open
              ? widget.onPaid
              : widget.onClose,
          // Una venta ya cobrada que se vuelve a ver no se está cobrando.
          title: widget.origin.sold ? l10n.saleViewTitle : l10n.saleTitle,
          about: widget.about,
        ),
        Expanded(
          child: loaded == null
              ? Center(
                  child: sale.hasError
                      ? Text(
                          cashFailureText(
                            l10n,
                            sale.error,
                            fallback: l10n.saleLoadError,
                          ),
                          style: text.bodyLarge,
                        )
                      : const CircularProgressIndicator(),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // De quién es va primero: una venta de cita es de su
                            // clienta, una rápida puede ser de alguien o de paso.
                            if (widget.origin.kind == SaleKind.quick &&
                                !loaded.voided)
                              SaleClientCard(
                                clientName: loaded.clientName,
                                editable: loaded.open,
                                onAssign: busy
                                    ? null
                                    : (clientId) =>
                                          _assignClient(loaded, clientId),
                              ),
                            SaleDetail(
                              sale: loaded,
                              refunded: _refundedOf(loaded),
                              // Un adelanto se cobra tal cual: no lleva productos.
                              products: widget.origin.deposit
                                  ? const []
                                  : products,
                              // Quién pudo venderlo; si no se sabe, no se pregunta.
                              sellers:
                                  ref.watch(sellersProvider).value ?? const [],
                              onProduct: busy || !loaded.open
                                  ? null
                                  : (productId, quantity) => _setProduct(
                                      loaded,
                                      productId,
                                      quantity,
                                    ),
                              onSeller: busy || !loaded.open
                                  ? null
                                  : (productId, professionalId) => _run(
                                      _Step.products,
                                      () => ref
                                          .read(cashDeskProvider)
                                          .setSeller(
                                            widget.origin,
                                            loaded,
                                            productId,
                                            professionalId,
                                          ),
                                    ),
                              // Un adelanto se cobra tal cual: tampoco descuentos.
                              onServiceDiscount:
                                  busy || !loaded.open || widget.origin.deposit
                                  ? null
                                  : (lineId, discount) => _run(
                                      _Step.discount,
                                      () => ref
                                          .read(cashDeskProvider)
                                          .setServiceDiscount(
                                            widget.origin,
                                            loaded,
                                            lineId,
                                            discount,
                                          ),
                                    ),
                              more: [
                                // Lo que se le hizo sin estar reservado se añade
                                // antes de cobrar la cita.
                                if (loaded.open &&
                                    !widget.origin.sold &&
                                    widget.origin.kind == SaleKind.appointment)
                                  ExtraServiceCard(
                                    currency: loaded.currency,
                                    onAdd: busy
                                        ? null
                                        : (
                                            serviceId,
                                            variantId,
                                            professionalId,
                                          ) => _addExtra(
                                            loaded,
                                            serviceId,
                                            variantId,
                                            professionalId,
                                          ),
                                  ),
                                // Con la venta vacía aún no hay a qué ponerle
                                // descuento; un adelanto no lo lleva.
                                if (loaded.open &&
                                    loaded.lines.isNotEmpty &&
                                    !widget.origin.deposit)
                                  SaleDiscountCard(
                                    discount: loaded.discount,
                                    currency: loaded.currency,
                                    onSet: busy
                                        ? null
                                        : (discount) =>
                                              _setDiscount(loaded, discount),
                                  ),
                              ],
                            ),
                            // Con la venta vacía aún no hay saldo que usar ni
                            // comprobante.
                            if (loaded.open && loaded.lines.isNotEmpty) ...[
                              // Tampoco saldo a favor en un adelanto.
                              if (!widget.origin.deposit)
                                SaleCreditCard(
                                  sale: loaded,
                                  onUse: busy
                                      ? null
                                      : (amount) => _useCredit(loaded, amount),
                                ),
                              if (options != null) ...[
                                const SizedBox(height: 24),
                                SaleDocumentSection(
                                  form: _document,
                                  options: options,
                                  total: loaded.total,
                                  currency: loaded.currency,
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: 440,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        border: Border(left: BorderSide(color: AppColors.mist)),
                      ),
                      child: _paying(
                        l10n,
                        text,
                        loaded,
                        methods,
                        options,
                        busy,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _paying(
    AppLocalizations l10n,
    TextTheme text,
    Sale sale,
    List<PaymentMethod> methods,
    DocumentOptions? options,
    bool busy,
  ) {
    final printer = ref.watch(ticketPrinterProvider).value;
    if (sale.voided) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.saleVoided,
              style: text.headlineMedium?.copyWith(
                fontSize: 24,
                color: AppColors.danger,
              ),
            ),
            // Si llegó a cobrarse, su ticket dice que está anulada y cómo se devolvió lo
            // cobrado. Una venta descartada sin cobrar no tiene ticket.
            if (sale.number != null) ...[
              const SizedBox(height: 22),
              SaleTicketButtons(
                onPrint: printer == null ? null : () => _print(sale, printer),
                printing: _printing,
                printFailure: _printFailureText(l10n),
                onTicket: () => setState(() => _ticket = true),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: widget.onPaid,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 68)),
              child: Text(l10n.cashDone),
            ),
          ],
        ),
      );
    }
    final refunded = _refundedOf(sale);
    if (sale.paid && _refunding) {
      return SaleRefundPanel(
        sale: sale,
        refunded: refunded,
        methods: methods,
        onRefunded: _reloadPaid,
        onClose: () => setState(() => _refunding = false),
      );
    }
    if (sale.paid && _voiding) {
      final failed = _failed;
      return SaleVoidPanel(
        sale: sale,
        methods: methods,
        busy: busy,
        failure: failed == null
            ? null
            : cashFailureText(
                l10n,
                failed.failure,
                fallback: l10n.saleVoidError,
              ),
        onVoid: (reason, methodId, toCredit) =>
            _void(sale, reason, methodId, toCredit),
        onCancel: () => setState(() {
          _voiding = false;
          _failed = null;
        }),
      );
    }
    if (sale.paid) {
      return SalePaidPanel(
        sale: sale,
        knownEmail: ref.watch(buyerHintsProvider(widget.origin)).value?.email,
        onPrint: printer == null ? null : () => _print(sale, printer),
        printing: _printing,
        printFailure: _printFailureText(l10n),
        onTicket: () => setState(() => _ticket = true),
        // El cobro de un adelanto no se anula: el adelanto se resuelve aparte.
        onVoid: widget.canVoid && !sale.deposit
            ? () => setState(() => _voiding = true)
            : null,
        // Devolver una parte pide que quede algo sin devolver: con una sola línea, o
        // con todas menos una ya devueltas, lo que cabe es anular.
        onRefund:
            widget.canVoid &&
                !sale.deposit &&
                sale.lines.length - refunded.length >= 2
            ? () => setState(() => _refunding = true)
            : null,
        onDone: widget.onPaid,
      );
    }
    final failed = _failed;
    final failure = failed == null
        ? null
        : NoticeBanner(
            text: cashFailureText(
              l10n,
              failed.failure,
              fallback: switch (failed.step) {
                _Step.paying => l10n.salePayError,
                _Step.credit => l10n.saleCreditError,
                _Step.discount => l10n.saleDiscountError,
                _Step.approval => l10n.saleApprovalError,
                _Step.products => l10n.saleProductError,
                _Step.voiding => l10n.saleVoidError,
                _Step.extra => l10n.saleExtraError,
                _Step.client => l10n.saleClientError,
              },
            ),
          );
    final big = FilledButton.styleFrom(minimumSize: const Size(0, 68));
    final nothingDue = sale.balanceDue <= 0;
    final ready =
        (nothingDue || _payment.payments(sale.balanceDue, methods) != null) &&
        _document.chosen(options, sale.total).ready;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: sale.needsApproval
            // Con el descuento sin aprobar no se cobra: primero, el PIN.
            ? [
                NoticeBanner(text: l10n.saleApprovalNeeded, blocking: false),
                const SizedBox(height: 16),
                TextField(
                  controller: _pin,
                  onChanged: (_) => _edited(),
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 6,
                  style: const TextStyle(fontSize: 20),
                  decoration: InputDecoration(
                    labelText: l10n.saleApprovalPin,
                    counterText: '',
                  ),
                ),
                if (failure != null) ...[const SizedBox(height: 16), failure],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: busy || _pin.text.length < 4
                      ? null
                      : () => _approve(sale),
                  style: big,
                  child: Text(l10n.saleApprove),
                ),
              ]
            : sale.lines.isEmpty
            // Una venta rápida recién abierta: aún no hay nada que cobrar.
            ? [
                Text(l10n.saleEmptyHint, style: text.bodyLarge),
                if (failure != null) ...[const SizedBox(height: 16), failure],
              ]
            : [
                if (nothingDue)
                  Text(l10n.saleNothingDue, style: text.bodyLarge)
                else
                  SalePaymentSection(
                    form: _payment,
                    methods: methods,
                    due: sale.balanceDue,
                    currency: sale.currency,
                  ),
                if (failure != null) ...[const SizedBox(height: 16), failure],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: busy || !ready ? null : () => _pay(sale, methods),
                  style: big,
                  child: Text(
                    _busy
                        ? l10n.salePaying
                        : nothingDue
                        ? l10n.saleCloseSettled
                        : l10n.salePay(
                            moneyText(sale.balanceDue, sale.currency),
                          ),
                  ),
                ),
              ],
      ),
    );
  }
}
