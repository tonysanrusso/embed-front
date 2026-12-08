import 'dart:typed_data';

import 'package:embed_staff/features/cash/domain/model/undecided_deposit.dart';
import 'package:embed_staff/features/cash/domain/model/cash_failure.dart';
import 'package:embed_staff/features/cash/domain/model/cash_history.dart';
import 'package:embed_staff/features/cash/domain/model/cash_session.dart';
import 'package:embed_staff/features/cash/domain/model/deposit.dart';
import 'package:embed_staff/features/cash/domain/model/payment.dart';
import 'package:embed_staff/features/cash/domain/model/payment_method.dart';
import 'package:embed_staff/features/cash/domain/model/pending_charge.dart';
import 'package:embed_staff/features/cash/domain/model/product.dart';
import 'package:embed_staff/features/cash/domain/model/sale.dart';
import 'package:embed_staff/features/cash/domain/model/sale_content.dart';
import 'package:embed_staff/features/cash/domain/model/sale_document.dart';
import 'package:embed_staff/features/cash/domain/model/sale_extras.dart';
import 'package:embed_staff/features/cash/domain/model/sale_origin.dart';
import 'package:embed_staff/features/cash/domain/model/sale_refund.dart';
import 'package:embed_staff/features/cash/domain/model/sold_sale.dart';
import 'package:embed_staff/features/cash/domain/model/ticket_delivery.dart';
import 'package:embed_staff/features/cash/domain/model/ticket_printer.dart';
import 'package:embed_staff/features/cash/domain/port/cash_gateway.dart';

/// Una línea con su importe antes de descuentos.
typedef _Priced = ({
  String description,
  double amount,
  String? lineId,
  SaleProduct? product,
});

/// Una caja de mentira. Hay dos citas por cobrar: la de Camila, de S/ 80, y la de Elena,
/// de S/ 80 con S/ 80 de adelanto ya pagado, así que no le queda nada. El centro da boleta
/// (que pide el documento por encima de S/ 700) y factura, y vende dos productos.
/// Recepción descuenta sola hasta el 15 %; por encima lo aprueba una administradora, cuyo
/// PIN es 9999.
class FakeCashGateway implements CashGateway {
  FakeCashGateway({bool open = true}) {
    if (open) {
      float = 200;
      opened = true;
    }
  }

  static const cashId = 'efectivo';
  static const yapeId = 'yape';
  static const adminPin = '9999';
  static const sessionId = 'caja-1';
  static const serum = Product(id: 'serum', name: 'Sérum', price: 140);
  static const sunscreen = Product(
    id: 'protector',
    name: 'Protector solar',
    price: 85,
  );

  /// Los que el centro vende además del sérum y el protector.
  List<Product> moreProducts = const [];

  /// El centro no tiene ningún producto dado de alta.
  bool noProducts = false;

  bool opened = false;

  /// La caja se abrió hoy; si no, viene abierta de otro día.
  bool openedToday = true;
  double float = 0;

  /// Lo cobrado en efectivo y lo que ha entrado o salido aparte.
  double cashCharged = 0;
  double moved = 0;

  /// Lo que falla la siguiente operación, si se pone.
  CashFailure? failure;

  /// Quedó una cita de ayer sin cobrar.
  bool leftFromYesterday = false;

  /// El saldo a favor que tienen las clientas.
  double credit = 0;

  /// El contenido que se ha dejado en cada venta, y las que tienen el descuento aprobado.
  final contents = <String, SaleContent>{};
  final approved = <String>{};

  /// Lo que vale el servicio de las citas.
  double price = 80;

  /// Las ventas rápidas abiertas, las descartadas y todas las ya cobradas.
  final quickSales = <String>[];
  final discarded = <String>[];
  final paidSales = <String>{};

  /// Lo que se ha hecho, en orden.
  final payments =
      <({String saleId, List<Payment> payments, SaleDocument? document})>[];
  final movements = <({bool incoming, double amount, String reason})>[];
  double? countedAtClosing;

  /// Los tickets que se han pedido y los que se han enviado, y si el correo sale.
  final ticketsAsked = <String>[];
  final ticketsSent = <({String saleId, String? email})>[];
  bool mailWorks = true;

  /// Las líneas devueltas de cada venta, lo devuelto en dinero de cada una y cómo se pidió
  /// cada devolución.
  final refundedOf = <String, Set<String>>{};
  final moneyBack = <String, double>{};
  final refunds =
      <
        ({
          String saleId,
          List<String> lineIds,
          String reason,
          String? methodId,
          bool toCredit,
        })
      >[];

  /// El adelanto cobrado de cada cita, y cómo se ha resuelto cada uno.
  final deposits = <String, Deposit>{
    'cita-ana': const Deposit(
      id: 'adelanto-ana',
      amount: 30,
      currency: 'PEN',
      state: DepositState.held,
    ),
  };
  final resolutions = <({String depositId, String? methodId, bool toCredit})>[];

  /// Las ventas cobradas, en el orden en que se cobraron; las anuladas después, y cómo.
  final sold = <SoldSale>[];
  final voidedSales = <String>{};
  final voids =
      <({String saleId, String reason, String? methodId, bool toCredit})>[];

  /// Los servicios que se han añadido a cada venta sin estar reservados, y las ventas
  /// que se han puesto a nombre de alguien.
  final extras =
      <
        String,
        List<({String serviceId, String? variantId, String professionalId})>
      >{};

  /// De quién se ha dicho que es cada venta rápida; `null` si se dejó de paso.
  final assigned = <String, String?>{};

  @override
  Future<List<ExtraService>> extraServices() async => const [
    ExtraService(
      id: 'cejas',
      name: 'Diseño de cejas',
      price: 40,
      hasVariants: false,
    ),
    ExtraService(
      id: 'laser',
      name: 'Depilación láser',
      price: 120,
      hasVariants: true,
    ),
  ];

  @override
  Future<ExtraChoices> extraChoices(String serviceId) async =>
      serviceId == 'laser'
      ? const ExtraChoices(
          variants: [
            (id: 'axilas', name: 'Axilas'),
            (id: 'piernas', name: 'Piernas'),
          ],
          professionals: [
            (id: 'carla', name: 'Carla Rojas'),
            (id: 'marta', name: 'Marta Díaz'),
          ],
        )
      : const ExtraChoices(
          variants: [],
          professionals: [(id: 'marta', name: 'Marta Díaz')],
        );

  @override
  Future<void> addExtraService(
    String saleId, {
    required String serviceId,
    required String professionalId,
    String? variantId,
  }) async {
    _failIfAsked();
    extras.putIfAbsent(saleId, () => []).add((
      serviceId: serviceId,
      variantId: variantId,
      professionalId: professionalId,
    ));
  }

  @override
  Future<List<SaleClient>> searchClients(String text) async => [
    if ('camila paredes'.contains(text.toLowerCase()))
      const SaleClient(
        id: 'camila',
        name: 'Camila Paredes Ríos',
        phone: '+51987654321',
      ),
    if ('lucia romero'.contains(text.toLowerCase()))
      const SaleClient(
        id: 'lucia',
        name: 'Lucía Romero',
        phone: '+51911222333',
      ),
  ];

  @override
  Future<void> assignClient(String saleId, String? clientId) async {
    _failIfAsked();
    assigned[saleId] = clientId;
  }

  void _failIfAsked() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  CashSession get _session => CashSession(
    id: sessionId,
    currency: 'PEN',
    openedAt: DateTime(2026, 11, 18, 8, 55),
    openedToday: openedToday,
    openingFloat: float,
    expectedCash: float + cashCharged + moved,
    breakdown: CashBreakdown(
      charged: cashCharged,
      refunded: 0,
      movedIn: movements
          .where((movement) => movement.incoming)
          .fold(0, (sum, movement) => sum + movement.amount),
      movedOut: movements
          .where((movement) => !movement.incoming)
          .fold(0, (sum, movement) => sum + movement.amount),
    ),
    byMethod: [
      MethodTotal(name: 'Efectivo', net: cashCharged),
      const MethodTotal(name: 'Yape', net: 0),
    ],
  );

  @override
  Future<CashSession?> current() async {
    _failIfAsked();
    return opened ? _session : null;
  }

  @override
  Future<CashSession> open(double openingFloat) async {
    _failIfAsked();
    opened = true;
    float = openingFloat;
    return _session;
  }

  @override
  Future<void> addMovement({
    required bool incoming,
    required double amount,
    required String reason,
  }) async {
    _failIfAsked();
    movements.add((incoming: incoming, amount: amount, reason: reason));
    moved += incoming ? amount : -amount;
  }

  @override
  Future<CashClosing> close({required double countedCash}) async {
    _failIfAsked();
    final expected = _session.expectedCash;
    opened = false;
    countedAtClosing = countedCash;
    return CashClosing(
      currency: 'PEN',
      expectedCash: expected,
      countedCash: countedCash,
    );
  }

  @override
  Future<List<PaymentMethod>> paymentMethods() async => const [
    PaymentMethod(id: cashId, name: 'Efectivo', cash: true),
    PaymentMethod(id: yapeId, name: 'Yape', cash: false),
  ];

  /// Quienes atienden en el centro: pueden haber vendido un producto.
  @override
  Future<List<Named>> sellers() async => const [
    (id: 'carla', name: 'Carla Rojas'),
    (id: 'marta', name: 'Marta Díaz'),
  ];

  @override
  Future<List<Product>> products() async =>
      noProducts ? const [] : [serum, sunscreen, ...moreProducts];

  @override
  Future<List<PendingCharge>> pending() async => [
    if (leftFromYesterday)
      PendingCharge(
        appointmentId: 'cita-ayer',
        clientName: 'Fiorella Chávez Mora',
        startsAt: DateTime(2026, 11, 17, 15, 30),
        today: false,
        total: 90,
        depositPaid: 0,
        allFinished: true,
      ),
    if (!paidSales.contains('venta-cita-camila'))
      PendingCharge(
        appointmentId: 'cita-camila',
        clientName: 'Camila Paredes Ríos',
        startsAt: DateTime(2026, 11, 18, 9),
        today: true,
        total: price,
        depositPaid: 0,
        allFinished: true,
      ),
    if (!paidSales.contains('venta-cita-elena'))
      PendingCharge(
        appointmentId: 'cita-elena',
        clientName: 'Elena Vargas Soto',
        startsAt: DateTime(2026, 11, 18, 9, 30),
        today: true,
        total: price,
        depositPaid: price,
        allFinished: false,
      ),
  ];

  @override
  Future<Sale> saleOf(String appointmentId) async {
    _failIfAsked();
    return _sale('venta-$appointmentId', changeGiven: 0);
  }

  /// El adelanto de una cita, de S/ 30: una sola línea, sin nada más.
  @override
  Future<Sale> depositSaleOf(String appointmentId) async {
    _failIfAsked();
    final saleId = 'adelanto-$appointmentId';
    return Sale(
      id: saleId,
      clientId: appointmentId.replaceFirst('cita-', ''),
      currency: 'PEN',
      lines: const [
        SaleLine(
          id: 'linea-adelanto',
          description: 'Adelanto de la cita',
          total: 30,
          discounted: 0,
        ),
      ],
      discount: null,
      discountTotal: 0,
      needsApproval: false,
      taxBase: 25.42,
      taxAmount: 4.58,
      total: 30,
      depositApplied: 0,
      creditApplied: 0,
      availableCredit: credit,
      balanceDue: 30,
      paid: paidSales.contains(saleId),
      changeGiven: 0,
      deposit: true,
      charged: paidSales.contains(saleId) ? 30 : 0,
    );
  }

  @override
  Future<Sale> sale(String saleId) async {
    _failIfAsked();
    return _sale(saleId, changeGiven: 0);
  }

  @override
  Future<Sale> openQuickSale() async {
    _failIfAsked();
    final saleId = 'venta-rapida-${quickSales.length + 1}';
    quickSales.add(saleId);
    return _sale(saleId, changeGiven: 0);
  }

  @override
  Future<void> discard(String saleId) async {
    _failIfAsked();
    discarded.add(saleId);
  }

  /// La venta tal como la calcularía el servidor: el servicio de la cita, si es de una,
  /// más sus productos, menos el descuento sobre el total, que se reparte entre las líneas.
  Sale _sale(String saleId, {required double changeGiven}) {
    final appointmentId = saleId.startsWith('venta-cita-')
        ? saleId.replaceFirst('venta-', '')
        : null;
    final content = contents[saleId];
    final priced = <_Priced>[
      if (appointmentId != null)
        (
          description: 'Depilación láser axilas',
          amount: price,
          lineId: 'linea-$appointmentId',
          product: null,
        ),
      for (final extra in extras[saleId] ?? const [])
        (
          description: extra.serviceId == 'laser'
              ? 'Depilación con láser'
              : 'Cejas con hilo',
          amount: extra.serviceId == 'laser' ? 120.0 : 40.0,
          lineId: 'extra-${extra.serviceId}',
          product: null,
        ),
      for (final product in content?.products ?? const <SaleProduct>[])
        (
          description: _product(product.productId).name,
          amount: _product(product.productId).price * product.quantity,
          lineId: null,
          product: product,
        ),
    ];
    // Como en el servidor: primero el descuento propio de cada servicio, y sobre lo que
    // queda, el del total.
    double ownOf(_Priced line) =>
        switch (content?.serviceDiscounts[line.lineId]) {
          null => 0.0,
          final own => own.percent ? line.amount * own.value / 100 : own.value,
        };
    final gross = priced.fold<double>(
      0,
      (sum, line) => sum + line.amount - ownOf(line),
    );
    final owned = priced.fold<double>(0, (sum, line) => sum + ownOf(line));
    final discount = content?.discount;
    final off = discount == null
        ? 0.0
        : discount.percent
        ? gross * discount.value / 100
        : discount.value;
    final total = gross - off;
    final deposit = appointmentId == 'cita-elena' ? total : 0.0;
    final used = content?.credit ?? 0;
    // Cobrada, lleva el número de ticket que se le dio al cobrarla.
    final sold = this.sold.indexWhere((one) => one.id == saleId);
    return Sale(
      id: saleId,
      number: sold < 0 ? null : this.sold[sold].number,
      clientId: assigned.containsKey(saleId)
          ? assigned[saleId]
          : appointmentId?.replaceFirst('cita-', ''),
      clientName: switch (assigned[saleId]) {
        'camila' => 'Camila Paredes Ríos',
        'lucia' => 'Lucía Romero',
        _ => null,
      },
      // Cobrada, lleva el comprobante que se pidió.
      documents: [
        for (final payment in payments.where((p) => p.saleId == saleId))
          if (payment.document case final document?)
            ChargedDocument(
              typeName: document.typeCode == 'FACTURA'
                  ? 'Factura'
                  : 'Boleta de venta',
              buyer: document.buyer,
            ),
      ],
      currency: 'PEN',
      lines: [
        for (final line in priced)
          SaleLine(
            id: line.lineId ?? 'linea-${line.product?.productId}',
            description: line.description,
            total:
                (line.amount - ownOf(line)) -
                (line.amount - ownOf(line)) * off / gross,
            discounted: ownOf(line) + (line.amount - ownOf(line)) * off / gross,
            appointmentLineId: line.lineId,
            productId: line.product?.productId,
            // Un servicio lo hace Carla; un producto lo vende quien se haya dicho.
            professionalId: line.product == null
                ? 'carla'
                : line.product?.professionalId,
            quantity: line.product?.quantity ?? 1,
            ownDiscount: ownOf(line),
          ),
      ],
      discount: discount,
      discountTotal: off + owned,
      needsApproval:
          gross + owned > 0 &&
          (off + owned) / (gross + owned) > 0.15 &&
          !approved.contains(saleId),
      taxBase: total / 1.18,
      taxAmount: total - total / 1.18,
      total: total,
      depositApplied: deposit,
      creditApplied: used,
      availableCredit: appointmentId == null ? 0 : credit,
      balanceDue: total - deposit - used,
      paid: paidSales.contains(saleId),
      changeGiven: changeGiven,
      voided: voidedSales.contains(saleId),
      // Lo cobrado en dinero: lo que no cubrieron el adelanto ni el saldo a favor.
      charged: paidSales.contains(saleId)
          ? total - deposit - used - (moneyBack[saleId] ?? 0)
          : 0,
    );
  }

  static Product _product(String id) =>
      [serum, sunscreen].firstWhere((product) => product.id == id);

  @override
  Future<void> update(
    String saleId,
    SaleContent content, {
    String? approvalPin,
  }) async {
    _failIfAsked();
    final discount = content.discount;
    if (discount != null && !discount.percent && discount.value > price) {
      throw const CashFailure(CashFailureReason.discountInvalid);
    }
    if (approvalPin == null) {
      // Al cambiar el contenido, la aprobación que hubiera deja de valer.
      approved.remove(saleId);
    } else if (approvalPin != adminPin) {
      throw const CashFailure(CashFailureReason.approvalDenied);
    } else {
      approved.add(saleId);
    }
    contents[saleId] = content;
  }

  @override
  Future<DocumentOptions> documentOptions() async => const DocumentOptions(
    types: [
      SaleDocumentType(
        code: 'BOLETA',
        name: 'Boleta de venta',
        requiresTaxpayer: false,
        identityAbove: 700,
        preferred: true,
      ),
      SaleDocumentType(
        code: 'FACTURA',
        name: 'Factura',
        requiresTaxpayer: true,
        identityAbove: null,
        preferred: false,
      ),
    ],
    buyerTypes: [
      BuyerDocumentType(
        code: 'DNI',
        name: 'DNI',
        company: false,
        digitsOnly: true,
      ),
      BuyerDocumentType(
        code: 'CE',
        name: 'Carné de extranjería',
        company: false,
        digitsOnly: false,
      ),
      BuyerDocumentType(
        code: 'RUC',
        name: 'RUC',
        company: true,
        digitsOnly: true,
      ),
    ],
  );

  /// Camila tiene su DNI en la ficha y unos datos fiscales guardados; Elena, solo nombre.
  @override
  Future<BuyerHints> buyerHints(String clientId) async => clientId == 'camila'
      ? const BuyerHints(
          person: Buyer(
            documentType: 'DNI',
            documentNumber: '45678903',
            name: 'Camila Paredes Ríos',
          ),
          taxpayer: Buyer(
            documentType: 'RUC',
            documentNumber: '20123456789',
            name: 'Estudio Paredes SAC',
            address: 'Av. Larco 123',
          ),
          email: 'camila@correo.pe',
        )
      : const BuyerHints(person: Buyer(name: 'Elena Vargas Soto'));

  @override
  Future<Sale> pay(
    String saleId,
    List<Payment> payments, {
    SaleDocument? document,
  }) async {
    _failIfAsked();
    this.payments.add((saleId: saleId, payments: payments, document: document));
    paidSales.add(saleId);
    final charged = payments.fold<double>(0, (sum, p) => sum + p.amount);
    sold.add(
      SoldSale(
        id: saleId,
        number: sold.length + 1,
        kind: saleId.startsWith('adelanto-')
            ? SaleKind.deposit
            : saleId.startsWith('venta-rapida-')
            ? SaleKind.quick
            : SaleKind.appointment,
        voided: false,
        soldAt: DateTime(2026, 11, 18, 10, sold.length),
        clientName: saleId.endsWith('camila')
            ? 'Camila Paredes Ríos'
            : saleId.endsWith('elena')
            ? 'Elena Vargas Soto'
            : null,
        currency: 'PEN',
        total: charged,
        items: saleId.startsWith('adelanto-')
            ? const ['Adelanto']
            : saleId.startsWith('venta-rapida-')
            ? const ['Serum vitamina C']
            : const ['Limpieza facial profunda'],
        paymentMethods: const ['Efectivo'],
        soldByName: 'Rosa Mendoza',
        // La cita de la venta es de ese día a las 9:00; la del adelanto, de otro día.
        appointmentAt: saleId.startsWith('venta-rapida-')
            ? null
            : saleId.startsWith('adelanto-')
            ? DateTime(2026, 11, 25, 9)
            : DateTime(2026, 11, 18, 9),
      ),
    );
    if (saleId.startsWith('adelanto-')) {
      return depositSaleOf(saleId.replaceFirst('adelanto-', ''));
    }
    var change = 0.0;
    for (final payment in payments) {
      if (payment.methodId == cashId) {
        cashCharged += payment.amount;
        change += (payment.cashReceived ?? payment.amount) - payment.amount;
      }
    }
    return _sale(saleId, changeGiven: change);
  }

  /// En una hoja ocupa 4 bytes; en una tira de rollo, 6.
  @override
  Future<Uint8List> ticket(String saleId, {TicketRoll? roll}) async {
    _failIfAsked();
    if (roll == null) {
      ticketsAsked.add(saleId);
      return Uint8List.fromList([37, 80, 68, 70]);
    }
    rollTicketsAsked.add((saleId: saleId, roll: roll));
    return Uint8List.fromList([37, 80, 68, 70, 45, 82]);
  }

  /// La impresora de tickets del centro, si tiene, y los tickets que se han pedido para
  /// ella.
  TicketPrinter? printer;
  final rollTicketsAsked = <({String saleId, TicketRoll roll})>[];

  @override
  Future<TicketPrinter?> ticketPrinter() async => printer;

  /// Sin email escrito va al de la ficha; solo Camila lo tiene.
  @override
  Future<TicketDelivery> sendTicket(String saleId, {String? email}) async {
    _failIfAsked();
    final recipient =
        email ?? (saleId.endsWith('camila') ? 'camila@correo.pe' : null);
    if (recipient == null) {
      throw const CashFailure(CashFailureReason.emailMissing);
    }
    ticketsSent.add((saleId: saleId, email: email));
    return TicketDelivery(recipient: recipient, sent: mailWorks);
  }

  /// A qué ventas se les ha preparado el WhatsApp, y a qué número si se escribió.
  final whatsappsAsked = <({String saleId, String? phone})>[];

  @override
  Future<Uri> ticketWhatsapp(String saleId, {String? phone}) async {
    _failIfAsked();
    whatsappsAsked.add((saleId: saleId, phone: phone));
    return Uri.parse('https://wa.me/${(phone ?? '+51987654321').substring(1)}');
  }

  @override
  Future<List<SoldSale>> sessionSales(String sessionId) async {
    _failIfAsked();
    return [
      for (final sale in sold.reversed)
        SoldSale(
          id: sale.id,
          number: sale.number,
          kind: sale.kind,
          voided: voidedSales.contains(sale.id),
          soldAt: sale.soldAt,
          clientName: sale.clientName,
          currency: sale.currency,
          total: sale.total,
          items: sale.items,
          paymentMethods: sale.paymentMethods,
          soldByName: sale.soldByName,
          appointmentAt: sale.appointmentAt,
          walkIn: sale.walkIn,
        ),
    ];
  }

  @override
  Future<void> voidSale(
    String saleId, {
    required String reason,
    String? refundMethodId,
    bool toCredit = false,
  }) async {
    _failIfAsked();
    voids.add((
      saleId: saleId,
      reason: reason,
      methodId: refundMethodId,
      toCredit: toCredit,
    ));
    voidedSales.add(saleId);
    paidSales.remove(saleId);
  }

  /// Los adelantos de citas canceladas que siguen sin decidir.
  List<UndecidedDeposit> undecided = [];

  @override
  Future<List<UndecidedDeposit>> undecidedDeposits() async {
    _failIfAsked();
    // Decidido uno, deja de estar.
    return [
      for (final one in undecided)
        if (deposits[one.appointmentId]?.state == DepositState.held) one,
    ];
  }

  @override
  Future<Deposit?> depositOf(String appointmentId) async {
    _failIfAsked();
    return deposits[appointmentId];
  }

  @override
  Future<Deposit> resolveDeposit(
    String depositId, {
    String? refundMethodId,
    bool toCredit = false,
  }) async {
    _failIfAsked();
    resolutions.add((
      depositId: depositId,
      methodId: refundMethodId,
      toCredit: toCredit,
    ));
    final entry = deposits.entries.firstWhere((e) => e.value.id == depositId);
    return deposits[entry.key] = Deposit(
      id: depositId,
      amount: entry.value.amount,
      currency: entry.value.currency,
      state: toCredit ? DepositState.credited : DepositState.refunded,
    );
  }

  /// La de hoy, abierta, y dos anteriores: a una le faltaron S/ 10 y la otra cuadró.
  @override
  Future<List<PastSession>> history() async {
    _failIfAsked();
    return [
      if (opened)
        PastSession(
          id: sessionId,
          open: true,
          currency: 'PEN',
          openedAt: DateTime(2026, 11, 18, 8, 55),
          closedAt: null,
          openingFloat: float,
          expectedCash: null,
          countedCash: null,
          difference: null,
        ),
      PastSession(
        id: 'caja-ayer',
        open: false,
        currency: 'PEN',
        openedAt: DateTime(2026, 11, 17, 9),
        closedAt: DateTime(2026, 11, 17, 19, 40),
        openingFloat: 200,
        expectedCash: 640,
        countedCash: 630,
        difference: -10,
      ),
      PastSession(
        id: 'caja-anteayer',
        open: false,
        currency: 'PEN',
        openedAt: DateTime(2026, 11, 16, 8, 58),
        closedAt: DateTime(2026, 11, 16, 19, 30),
        openingFloat: 200,
        expectedCash: 500,
        countedCash: 500,
        difference: 0,
      ),
      // Se quedó abierta de un día para otro.
      PastSession(
        id: 'caja-olvidada',
        open: false,
        currency: 'PEN',
        openedAt: DateTime(2026, 11, 13, 15, 33),
        closedAt: DateTime(2026, 11, 14, 14, 9),
        openingFloat: 200,
        expectedCash: 400,
        countedCash: 405,
        difference: 5,
      ),
    ];
  }

  @override
  Future<SessionDetail> sessionDetail(String sessionId) async {
    _failIfAsked();
    return sessionId == 'caja-ayer'
        ? SessionDetail(
            byMethod: const [
              MethodTotal(name: 'Efectivo', net: 460),
              MethodTotal(name: 'Yape', net: 310, fee: 9.15),
            ],
            movements: [
              SessionMovement(
                incoming: false,
                amount: 20,
                reason: 'Compra de algodón',
                at: DateTime(2026, 11, 17, 11, 20),
                recordedBy: 'Lucía Vega',
              ),
            ],
            sales: 12,
            notes: 'Falta un billete',
          )
        // Como el servidor: una caja sin cobros no trae ningún método.
        : const SessionDetail(
            byMethod: [],
            movements: [],
            sales: 0,
            notes: null,
          );
  }

  @override
  Future<Set<String>> refundedLines(String saleId) async {
    _failIfAsked();
    return {...?refundedOf[saleId]};
  }

  /// Lo devuelto vuelve en dinero, salvo que se pida como saldo a favor.
  @override
  Future<SaleRefund> refundLines(
    String saleId, {
    required List<String> lineIds,
    required String reason,
    String? refundMethodId,
    bool toCredit = false,
  }) async {
    _failIfAsked();
    refunds.add((
      saleId: saleId,
      lineIds: lineIds,
      reason: reason,
      methodId: refundMethodId,
      toCredit: toCredit,
    ));
    refundedOf.putIfAbsent(saleId, () => {}).addAll(lineIds);
    final amount = _sale(saleId, changeGiven: 0).lines
        .where((line) => lineIds.contains(line.id))
        .fold<double>(0, (sum, line) => sum + line.total);
    if (!toCredit) {
      moneyBack[saleId] = (moneyBack[saleId] ?? 0) + amount;
    }
    return SaleRefund(
      currency: 'PEN',
      moneyRefunded: toCredit ? 0 : amount,
      creditAdded: toCredit ? amount : 0,
    );
  }
}
