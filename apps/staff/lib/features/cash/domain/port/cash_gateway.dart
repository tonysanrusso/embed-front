import '../model/undecided_deposit.dart';

import 'dart:typed_data';

import '../model/cash_history.dart';
import '../model/cash_session.dart';
import '../model/deposit.dart';
import '../model/payment.dart';
import '../model/payment_method.dart';
import '../model/pending_charge.dart';
import '../model/product.dart';
import '../model/sale.dart';
import '../model/sale_content.dart';
import '../model/sale_document.dart';
import '../model/sale_extras.dart';
import '../model/sale_refund.dart';
import '../model/sold_sale.dart';
import '../model/ticket_delivery.dart';
import '../model/ticket_printer.dart';

/// Lo que la caja necesita del servidor. Las operaciones lanzan `CashFailure`. La llevan
/// recepción y las administradoras.
abstract interface class CashGateway {
  /// La caja abierta; `null` si está cerrada.
  Future<CashSession?> current();

  /// Abre la caja con el efectivo que hay de fondo.
  Future<CashSession> open(double openingFloat);

  /// Anota una entrada o una salida de efectivo que no es una venta, con su motivo.
  Future<void> addMovement({
    required bool incoming,
    required double amount,
    required String reason,
  });

  /// Cierra la caja con el efectivo contado, y dice cómo ha quedado.
  Future<CashClosing> close({required double countedCash});

  /// Los métodos de pago que el centro acepta, en su orden.
  Future<List<PaymentMethod>> paymentMethods();

  /// Las citas con algo por cobrar, por hora: las de hoy y las que quedaron de otro día.
  Future<List<PendingCharge>> pending();

  /// La venta de una cita, preparada por el servidor con sus servicios y lo ya pagado.
  Future<Sale> saleOf(String appointmentId);

  /// El cobro del adelanto de una cita que aún lo espera, preparado por el servidor.
  Future<Sale> depositSaleOf(String appointmentId);

  /// Una venta por su identificador, como está ahora.
  Future<Sale> sale(String saleId);

  /// Abre una venta rápida: sin cita ni ficha, y vacía.
  Future<Sale> openQuickSale();

  /// Descarta una venta que no se ha cobrado.
  Future<void> discard(String saleId);

  /// Los productos que el centro vende, en su orden.
  Future<List<Product>> products();

  /// Los servicios que el centro ofrece, para añadir al cobro uno que se hizo sin estar
  /// reservado.
  Future<List<ExtraService>> extraServices();

  /// Las variantes de ese servicio y quién lo hace.
  Future<ExtraChoices> extraChoices(String serviceId);

  /// Quiénes pueden haber vendido un producto: las personas que atienden, por nombre.
  Future<List<Named>> sellers();

  /// Añade a la venta de una cita un servicio que se hizo en la sesión: queda también en
  /// la agenda, ya finalizado. No vale para uno con consentimiento.
  Future<void> addExtraService(
    String saleId, {
    required String serviceId,
    required String professionalId,
    String? variantId,
  });

  /// Las fichas cuyo nombre, teléfono o documento contiene ese texto.
  Future<List<SaleClient>> searchClients(String text);

  /// Pone una venta rápida a nombre de esa ficha, para que cuente en su historial, o la
  /// deja de paso con `null`.
  Future<void> assignClient(String saleId, String? clientId);

  /// Deja la venta con ese contenido, que sustituye entero al que tenía. Con
  /// [approvalPin], el PIN de una administradora, queda aprobado un descuento que pase
  /// del límite del centro.
  Future<void> update(
    String saleId,
    SaleContent content, {
    String? approvalPin,
  });

  /// Los comprobantes que el centro puede dar y cómo se identifica a quien compra.
  Future<DocumentOptions> documentOptions();

  /// Lo que ya se sabe de la clienta para el comprobante.
  Future<BuyerHints> buyerHints(String clientId);

  /// Cobra una venta. Los pagos tienen que sumar justo lo que queda por cobrar. Sin
  /// [document], el comprobante es el que el país propone, sin datos de quien compra.
  Future<Sale> pay(
    String saleId,
    List<Payment> payments, {
    SaleDocument? document,
  });

  /// El ticket de una venta cobrada, en PDF: en una hoja, para verlo, o, con [roll], en una
  /// tira del ancho de ese rollo, para imprimirlo.
  Future<Uint8List> ticket(String saleId, {TicketRoll? roll});

  /// La impresora de tickets del centro; `null` si no tiene.
  Future<TicketPrinter?> ticketPrinter();

  /// Envía el ticket por email: a [email] o, sin él, al de la ficha de la clienta.
  Future<TicketDelivery> sendTicket(String saleId, {String? email});

  /// El enlace que abre WhatsApp con el mensaje del centro y el enlace al ticket: va a
  /// [phone] o, sin él, al teléfono de la ficha de la clienta. No envía nada.
  Future<Uri> ticketWhatsapp(String saleId, {String? phone});

  /// Las ventas cobradas en una caja, de la más reciente a la más antigua.
  Future<List<SoldSale>> sessionSales(String sessionId);

  /// Anula una venta cobrada, con su motivo. Lo cobrado vuelve con [refundMethodId] o,
  /// con [toCredit], queda como saldo a favor de la clienta. Solo una administradora.
  Future<void> voidSale(
    String saleId, {
    required String reason,
    String? refundMethodId,
    bool toCredit = false,
  });

  /// El adelanto cobrado de una cita; `null` si no tiene ninguno.
  Future<Deposit?> depositOf(String appointmentId);

  /// Los adelantos de citas canceladas que siguen sin decidir, de la cita más antigua a
  /// la más reciente.
  Future<List<UndecidedDeposit>> undecidedDeposits();

  /// Decide qué pasa con el adelanto de una cita cancelada a tiempo: se devuelve con
  /// [refundMethodId] (solo una administradora) o, con [toCredit], queda como saldo a
  /// favor.
  Future<Deposit> resolveDeposit(
    String depositId, {
    String? refundMethodId,
    bool toCredit = false,
  });

  /// Las cajas de los últimos treinta días, de la más reciente a la más antigua.
  Future<List<PastSession>> history();

  /// Lo que pasó en una caja.
  Future<SessionDetail> sessionDetail(String sessionId);

  /// Las líneas de una venta que ya se han devuelto.
  Future<Set<String>> refundedLines(String saleId);

  /// Devuelve esas líneas de una venta cobrada, enteras, con su motivo. El dinero vuelve
  /// con [refundMethodId] o, con [toCredit], pasa a saldo a favor. Solo una administradora.
  Future<SaleRefund> refundLines(
    String saleId, {
    required List<String> lineIds,
    required String reason,
    String? refundMethodId,
    bool toCredit = false,
  });
}
