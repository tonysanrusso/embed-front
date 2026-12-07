import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/links/link_opener.dart';
import '../../../core/printing/ticket_printing.dart';
import '../domain/model/cash_failure.dart';
import '../domain/model/cash_session.dart';
import '../domain/model/deposit.dart';
import '../domain/model/payment.dart';
import '../domain/model/sale.dart';
import '../domain/model/sale_content.dart';
import '../domain/model/sale_document.dart';
import '../domain/model/sale_origin.dart';
import '../domain/model/sale_refund.dart';
import '../domain/model/ticket_delivery.dart';
import '../domain/model/ticket_printer.dart';
import 'cash_ports.dart';

// No se descarta al dejar de mirarlo: tras cobrar todavía tiene que poner al día la caja.
final cashDeskProvider = Provider<CashDesk>(CashDesk.new);

/// Lo que se hace en la caja, poniendo al día lo que se ve de ella. Las operaciones lanzan
/// `CashFailure`.
class CashDesk {
  const CashDesk(this._ref);

  final Ref _ref;

  /// Abre la caja con el efectivo que hay de fondo.
  Future<void> open(double openingFloat) async {
    await _ref.read(cashGatewayProvider).open(openingFloat);
    _changed();
  }

  /// Anota una entrada o una salida de efectivo.
  Future<void> addMovement({
    required bool incoming,
    required double amount,
    required String reason,
  }) async {
    await _ref
        .read(cashGatewayProvider)
        .addMovement(incoming: incoming, amount: amount, reason: reason.trim());
    _changed();
  }

  /// Cierra la caja con el efectivo contado y dice cómo ha quedado.
  Future<CashClosing> close({required double countedCash}) async {
    final closing = await _ref
        .read(cashGatewayProvider)
        .close(countedCash: countedCash);
    _changed();
    return closing;
  }

  /// Abre una venta rápida, vacía, y dice cuál es.
  Future<SaleOrigin> openQuickSale() async {
    final sale = await _ref.read(cashGatewayProvider).openQuickSale();
    return SaleOrigin.quick(sale.id);
  }

  /// Se sale de una venta sin cobrarla. Una venta rápida se descarta; la de una cita
  /// sigue ahí. La caja se pone al día, por si algo cambió fuera.
  Future<void> leave(SaleOrigin origin) async {
    if (origin.discardable) {
      try {
        await _ref.read(cashGatewayProvider).discard(origin.id);
      } on CashFailure {
        // Si no se llega al servidor, la venta se queda abierta allí, vacía o a medias:
        // no se cobra sola ni estorba, y aquí no hay más que hacer.
      }
    }
    _changed();
  }

  /// Usa en la venta ese importe del saldo a favor de la clienta, o deja de usarlo si es
  /// cero.
  Future<void> useCredit(SaleOrigin origin, Sale sale, double amount) =>
      _update(origin, sale.id, sale.content.withCredit(amount));

  /// Deja en la venta esa cantidad de ese producto; con cero, lo quita. Uno nuevo nace
  /// vendido por quien hizo los servicios de la cita, si fue una sola persona.
  Future<void> setProduct(
    SaleOrigin origin,
    Sale sale,
    String productId,
    double quantity,
  ) => _update(
    origin,
    sale.id,
    sale.content.withProduct(
      productId,
      quantity,
      seller: sale.soleProfessionalId,
    ),
  );

  /// Apunta quién vendió ese producto de la venta, o nadie en concreto con `null`.
  Future<void> setSeller(
    SaleOrigin origin,
    Sale sale,
    String productId,
    String? professionalId,
  ) => _update(
    origin,
    sale.id,
    sale.content.withSeller(productId, professionalId),
  );

  /// Añade a la venta de una cita un servicio que se hizo en la sesión sin estar
  /// reservado, y la vuelve a pedir para verla como queda.
  Future<void> addExtraService(
    SaleOrigin origin,
    String saleId, {
    required String serviceId,
    required String professionalId,
    String? variantId,
  }) async {
    await _ref
        .read(cashGatewayProvider)
        .addExtraService(
          saleId,
          serviceId: serviceId,
          professionalId: professionalId,
          variantId: variantId,
        );
    _ref.invalidate(saleProvider(origin));
  }

  /// Pone una venta rápida a nombre de alguien, para que cuente en su historial, o la
  /// deja de paso con `null`.
  Future<void> assignClient(
    SaleOrigin origin,
    String saleId,
    String? clientId,
  ) async {
    await _ref.read(cashGatewayProvider).assignClient(saleId, clientId);
    _ref.invalidate(saleProvider(origin));
  }

  /// Pone ese descuento en ese servicio de la cita que se cobra, o se lo quita.
  Future<void> setServiceDiscount(
    SaleOrigin origin,
    Sale sale,
    String appointmentLineId,
    SaleDiscount? discount,
  ) => _update(
    origin,
    sale.id,
    sale.content.withServiceDiscount(appointmentLineId, discount),
  );

  /// Pone ese descuento sobre el total de la venta, o lo quita.
  Future<void> setDiscount(
    SaleOrigin origin,
    Sale sale,
    SaleDiscount? discount,
  ) => _update(origin, sale.id, sale.content.withDiscount(discount));

  /// Aprueba, con el PIN de una administradora, el descuento de la venta.
  Future<void> approveDiscount(SaleOrigin origin, Sale sale, String pin) =>
      _update(origin, sale.id, sale.content, approvalPin: pin);

  /// Cambia el contenido de la venta y vuelve a pedirla para verla como queda.
  Future<void> _update(
    SaleOrigin origin,
    String saleId,
    SaleContent content, {
    String? approvalPin,
  }) async {
    await _ref
        .read(cashGatewayProvider)
        .update(saleId, content, approvalPin: approvalPin);
    _ref.invalidate(saleProvider(origin));
  }

  /// Cobra una venta, con el comprobante elegido.
  Future<Sale> pay(
    String saleId,
    List<Payment> payments, {
    SaleDocument? document,
  }) async {
    final sale = await _ref
        .read(cashGatewayProvider)
        .pay(saleId, payments, document: document);
    _changed();
    return sale;
  }

  /// Envía por email el ticket de una venta cobrada: al email escrito o, si no se ha
  /// escrito ninguno, al de la ficha de la clienta.
  Future<TicketDelivery> sendTicket(String saleId, String email) {
    final written = email.trim();
    return _ref
        .read(cashGatewayProvider)
        .sendTicket(saleId, email: written.isEmpty ? null : written);
  }

  /// Abre WhatsApp con el ticket de una venta cobrada, listo para enviar: al número escrito
  /// o, si no se ha escrito ninguno, al de la ficha de la clienta. Dice si se ha abierto.
  Future<bool> sendTicketByWhatsapp(String saleId, String phone) async {
    final written = phone.trim();
    final link = await _ref
        .read(cashGatewayProvider)
        .ticketWhatsapp(saleId, phone: written.isEmpty ? null : written);
    return _ref.read(linkOpenerProvider)(link);
  }

  /// Imprime el ticket de una venta cobrada en la impresora de tickets del centro. Lanza
  /// `CashFailure` si no se consigue el ticket, y `TicketNotPrinted` si no llega a la
  /// impresora.
  Future<void> printTicket(String saleId, TicketPrinter printer) async {
    final ticket = await _ref
        .read(cashGatewayProvider)
        .ticket(saleId, roll: printer.roll);
    await _ref.read(ticketPrintingProvider).print(ticket, host: printer.host);
  }

  /// Anula una venta cobrada, con su motivo. Lo cobrado vuelve con ese método o queda
  /// como saldo a favor. Después todo se pone al día: la venta, la caja y sus ventas.
  Future<void> voidSale(
    SaleOrigin origin,
    Sale sale, {
    required String reason,
    String? refundMethodId,
    bool toCredit = false,
  }) async {
    await _ref
        .read(cashGatewayProvider)
        .voidSale(
          sale.id,
          reason: reason.trim(),
          refundMethodId: refundMethodId,
          toCredit: toCredit,
        );
    _ref.invalidate(saleProvider(origin));
    _ref.invalidate(sessionSalesProvider);
    _changed();
  }

  /// Decide qué pasa con el adelanto de una cita cancelada: se devuelve con ese método o
  /// queda como saldo a favor. Dice cómo ha quedado.
  Future<Deposit> resolveDeposit(
    Deposit deposit, {
    String? refundMethodId,
    bool toCredit = false,
  }) async {
    final resolved = await _ref
        .read(cashGatewayProvider)
        .resolveDeposit(
          deposit.id,
          refundMethodId: refundMethodId,
          toCredit: toCredit,
        );
    // Una devolución en efectivo sale del cajón.
    _changed();
    return resolved;
  }

  /// Devuelve esas líneas de una venta cobrada, con su motivo, y dice cuánto ha vuelto en
  /// dinero y cuánto ha pasado a saldo a favor.
  Future<SaleRefund> refundLines(
    Sale sale, {
    required List<String> lineIds,
    required String reason,
    String? refundMethodId,
    bool toCredit = false,
  }) async {
    final refund = await _ref
        .read(cashGatewayProvider)
        .refundLines(
          sale.id,
          lineIds: lineIds,
          reason: reason.trim(),
          refundMethodId: refundMethodId,
          toCredit: toCredit,
        );
    _ref.invalidate(refundedLinesProvider(sale.id));
    _changed();
    return refund;
  }

  /// Vuelve a pedir la caja y lo que hay por cobrar: lo llama también quien ve que algo
  /// ha cambiado fuera (otra tablet cobró, o la caja se cerró).
  void refresh() => _changed();

  void _changed() {
    _ref.invalidate(cashSessionProvider);
    _ref.invalidate(pendingChargesProvider);
    _ref.invalidate(undecidedDepositsProvider);
  }
}
