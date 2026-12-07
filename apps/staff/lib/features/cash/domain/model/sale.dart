import 'dart:math';

import 'cents.dart';
import 'sale_content.dart';
import 'sale_document.dart';

/// Una línea de una venta: un servicio, un producto o un adelanto.
class SaleLine {
  const SaleLine({
    required this.id,
    required this.description,
    required this.total,
    required this.discounted,
    this.appointmentLineId,
    this.productId,
    this.professionalId,
    this.quantity = 1,
    this.ownDiscount = 0,
  });

  final String id;
  final String description;

  /// Lo que se paga por la línea, con todos los descuentos ya quitados.
  final double total;

  /// Todo lo descontado en la línea: lo suyo y su parte del descuento sobre el total.
  final double discounted;

  /// El servicio de la cita que se cobra; `null` si no es un servicio.
  final String? appointmentLineId;

  /// El producto que se vende; `null` si no es un producto.
  final String? productId;

  /// Quién hizo el servicio o vendió el producto.
  final String? professionalId;
  final double quantity;

  /// El descuento propio de la línea, en importe.
  final double ownDiscount;

  /// Lo que valía antes de los descuentos.
  double get gross => fromCents(toCents(total) + toCents(discounted));
}

/// Una venta tal como la calcula el servidor: qué se cobra, con su impuesto, lo que ya
/// estaba pagado y lo que queda.
class Sale {
  const Sale({
    required this.id,
    this.number,
    required this.clientId,
    this.clientName,
    required this.currency,
    required this.lines,
    required this.discount,
    required this.discountTotal,
    required this.needsApproval,
    required this.taxBase,
    required this.taxAmount,
    required this.total,
    required this.depositApplied,
    required this.creditApplied,
    required this.availableCredit,
    required this.balanceDue,
    required this.paid,
    required this.changeGiven,
    this.voided = false,
    this.deposit = false,
    this.charged = 0,
    this.documents = const [],
    this.notes,
  });

  final String id;

  /// Su número de ticket; `null` mientras no se cobra.
  final int? number;

  /// De quién es; `null` en una venta de paso, sin ficha.
  final String? clientId;

  /// Su nombre, si es de alguien.
  final String? clientName;
  final String currency;
  final List<SaleLine> lines;

  /// El descuento sobre el total, si lo hay.
  final SaleDiscount? discount;

  /// Todo lo descontado, en las líneas y sobre el total.
  final double discountTotal;

  /// El descuento pasa del límite del centro y aún no lo ha aprobado una administradora:
  /// así no se puede cobrar.
  final bool needsApproval;

  /// El importe sin impuesto, y el impuesto.
  final double taxBase;
  final double taxAmount;
  final double total;

  /// El adelanto ya cobrado que se descuenta.
  final double depositApplied;

  /// El saldo a favor de la clienta que se usa.
  final double creditApplied;

  /// El saldo a favor que la clienta tiene, lo use o no en esta venta.
  final double availableCredit;

  /// Lo que queda por cobrar ahora.
  final double balanceDue;

  /// Ya está cobrada.
  final bool paid;

  /// Se anuló después de cobrarse, o se descartó sin cobrar.
  final bool voided;

  /// Es el cobro del adelanto de una cita: no se anula, el adelanto se resuelve aparte.
  final bool deposit;

  /// Lo que se cobró en dinero y no se ha devuelto: lo que hay que devolver si se anula.
  final double charged;

  /// Aún se está preparando: se le puede cambiar el contenido y cobrar.
  bool get open => !paid && !voided;

  /// Quien hizo todos los servicios de la venta, si fue una sola persona: es quien, salvo
  /// que se diga otra cosa, vendió lo que la clienta se lleva. `null` si no hay servicios
  /// o los hicieron varias.
  String? get soleProfessionalId {
    final who = {
      for (final line in lines)
        if (line.appointmentLineId != null) line.professionalId,
    };
    return who.length == 1 ? who.single : null;
  }

  /// El comprobante que se pidió al cobrarla; vacío mientras no se cobra.
  final List<ChargedDocument> documents;

  /// El vuelto que se dio, si se pagó con más efectivo del debido.
  final double changeGiven;
  final String? notes;

  /// Ese importe del saldo a favor se puede usar en esta venta: es algo, y no pasa de lo
  /// que cabe.
  bool creditFits(double amount) =>
      amount > 0 && toCents(amount) <= toCents(usableCredit);

  /// Lo más que puede usar de su saldo a favor en esta venta: todo el que tiene, sin
  /// pasar de lo que quedaría por cobrar sin él.
  double get usableCredit => fromCents(
    min(toCents(availableCredit), toCents(balanceDue) + toCents(creditApplied)),
  );

  /// Lo que la venta lleva y se puede cambiar, para enviarlo entero con cada cambio. El
  /// descuento propio de un servicio o de un producto vuelve como importe, que es como el
  /// servidor lo guarda.
  SaleContent get content => SaleContent(
    products: [
      for (final line in lines)
        if (line.productId case final productId?)
          SaleProduct(
            productId: productId,
            quantity: line.quantity,
            professionalId: line.professionalId,
            discount: line.ownDiscount > 0
                ? SaleDiscount.amount(line.ownDiscount)
                : null,
          ),
    ],
    serviceDiscounts: {
      for (final line in lines)
        if (line.appointmentLineId case final lineId? when line.ownDiscount > 0)
          lineId: SaleDiscount.amount(line.ownDiscount),
    },
    discount: discount,
    credit: creditApplied,
    notes: notes,
  );
}
