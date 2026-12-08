import '../domain/model/undecided_deposit.dart';

import 'dart:typed_data';

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/branch_directory.dart';
import '../domain/model/appointment_ending.dart';
import '../domain/model/cash_failure.dart';
import '../domain/model/cash_history.dart';
import '../domain/model/cash_session.dart';
import '../domain/model/cents.dart';
import '../domain/model/deposit.dart';
import '../domain/model/payment.dart';
import '../domain/model/payment_method.dart';
import '../domain/model/pending_charge.dart';
import '../domain/model/product.dart';
import '../domain/model/sale.dart';
import '../domain/model/sale_content.dart';
import '../domain/model/sale_document.dart';
import '../domain/model/sale_extras.dart';
import '../domain/model/sale_origin.dart';
import '../domain/model/sale_refund.dart';
import '../domain/model/sold_sale.dart';
import '../domain/model/ticket_delivery.dart';
import '../domain/model/ticket_printer.dart';
import '../domain/port/cash_gateway.dart';

/// La caja contra la API de la app. Los importes de una venta los calcula siempre el
/// servidor; aquí solo se suma lo ya cobrado de una venta de la lista, en céntimos.
class CashApiGateway implements CashGateway {
  const CashApiGateway(this._client, this._branches);

  // Que la caja esté cerrada no es un fallo al preguntar por ella: es su estado.
  static const _noSession = 'ERR-SAL-4041';

  // Lo mismo una cita sin adelanto cobrado.
  static const _noDeposit = 'ERR-SAL-4043';

  // Códigos de error del back (tabla de app-api.yaml) que la caja distingue.
  static const _reasons = {
    _noSession: CashFailureReason.closed,
    'ERR-SAL-4221': CashFailureReason.closed,
    'ERR-SAL-409': CashFailureReason.alreadyOpen,
    'ERR-SAL-4229': CashFailureReason.invalidAmount,
    'ERR-SAL-4224': CashFailureReason.discountInvalid,
    // Se quiso cobrar con un descuento aún sin aprobar: se enseña como está.
    'ERR-SAL-4225': CashFailureReason.outdated,
    'ERR-STF-4032': CashFailureReason.approvalDenied,
    'ERR-SAL-4226': CashFailureReason.invalidPayment,
    'ERR-SAL-4227': CashFailureReason.buyerInvalid,
    // El saldo a favor ya no es el que se veía: se usó o se devolvió en otra parte.
    'ERR-SAL-4228': CashFailureReason.outdated,
    'ERR-SAL-4233': CashFailureReason.emailMissing,
    'ERR-SAL-4234': CashFailureReason.phoneMissing,
    // El adelanto ya estaba resuelto: lo decidió otra tablet.
    'ERR-SAL-4231': CashFailureReason.outdated,
    // El comprobante ya tenía número: otra tablet lo anotó.
    'ERR-SAL-4232': CashFailureReason.outdated,
    'ERR-SAL-4042': CashFailureReason.outdated,
    'ERR-SAL-404': CashFailureReason.outdated,
    'ERR-SAL-4223': CashFailureReason.outdated,
    'ERR-CTR-4031': CashFailureReason.centerSuspended,
  };

  final ApiClient _client;
  final BranchDirectory _branches;

  @override
  Future<CashSession?> current() async {
    try {
      final session = await _client.send(
        (api) => api.getAppCashApi().getCurrentCashSession(),
      );
      return await _session(session);
    } on ApiRejection catch (rejection) {
      if (rejection.code == _noSession) {
        return null;
      }
      throw CashFailure(
        _reasons[rejection.code] ?? CashFailureReason.unexpected,
      );
    } on ApiUnreachable {
      throw const CashFailure(CashFailureReason.unreachable);
    } on ApiFailure {
      throw const CashFailure(CashFailureReason.unexpected);
    }
  }

  @override
  Future<CashSession> open(double openingFloat) => _guarded(() async {
    final session = await _client.send(
      (api) => api.getAppCashApi().openCashSession(
        cashOpeningRequest: dto.CashOpeningRequest(openingFloat: openingFloat),
      ),
    );
    return _session(session);
  });

  @override
  Future<void> addMovement({
    required bool incoming,
    required double amount,
    required String reason,
  }) => _guarded(
    () => _client.send(
      (api) => api.getAppCashApi().addCashMovement(
        cashMovementRequest: dto.CashMovementRequest(
          type: incoming ? dto.CashMovementType.IN : dto.CashMovementType.OUT,
          amount: amount,
          reason: reason,
        ),
      ),
    ),
  );

  @override
  Future<CashClosing> close({required double countedCash}) => _guarded(
    () async {
      final closed = await _client.send(
        (api) => api.getAppCashApi().closeCashSession(
          cashClosingRequest: dto.CashClosingRequest(countedCash: countedCash),
        ),
      );
      return CashClosing(
        currency: closed.currency,
        expectedCash: closed.expectedCash.toDouble(),
        countedCash: (closed.countedCash ?? countedCash).toDouble(),
      );
    },
  );

  @override
  Future<List<PaymentMethod>> paymentMethods() => _guarded(() async {
    final methods = await _client.send(
      (api) => api.getAppCenterApi().listPaymentMethods(),
    );
    return [
      for (final method in [
        ...methods,
      ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
        if (method.enabled)
          PaymentMethod(
            id: method.id,
            name: method.name,
            cash: method.kind == dto.PaymentMethodKind.CASH,
          ),
    ];
  });

  @override
  Future<List<PendingCharge>> pending() => _guarded(() async {
    final charges = await _client.send(
      (api) => api.getAppSalesApi().listPendingCharges(),
    );
    final branch = await _branches.main();
    final now = branch.now();
    bool today(DateTime local) =>
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    return [
      for (final charge in charges)
        PendingCharge(
          appointmentId: charge.appointmentId,
          clientName: charge.clientName,
          startsAt: branch.wallClock(charge.startsAt),
          today: today(branch.wallClock(charge.startsAt)),
          total: charge.total.toDouble(),
          depositPaid: charge.depositPaid.toDouble(),
          allFinished: charge.allFinished,
        ),
    ];
  });

  @override
  Future<Sale> saleOf(String appointmentId) => _guarded(() async {
    final sale = await _client.send(
      (api) => api.getAppSalesApi().prepareAppointmentSale(id: appointmentId),
    );
    return _sale(sale);
  });

  @override
  Future<Sale> depositSaleOf(String appointmentId) => _guarded(() async {
    final sale = await _client.send(
      (api) => api.getAppSalesApi().prepareDepositSale(id: appointmentId),
    );
    return _sale(sale);
  });

  @override
  Future<Sale> sale(String saleId) => _guarded(() async {
    final sale = await _client.send(
      (api) => api.getAppSalesApi().getSale(id: saleId),
    );
    return _sale(sale);
  });

  @override
  Future<Sale> openQuickSale() => _guarded(() async {
    final sale = await _client.send(
      (api) => api.getAppSalesApi().openQuickSale(),
    );
    return _sale(sale);
  });

  @override
  Future<void> discard(String saleId) => _guarded(
    () => _client.send((api) => api.getAppSalesApi().discardSale(id: saleId)),
  );

  @override
  Future<List<Product>> products() => _guarded(() async {
    final products = await _client.send(
      (api) => api.getAppCatalogApi().listProducts(active: true),
    );
    return [
      for (final product in [
        ...products,
      ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
        Product(
          id: product.id,
          name: product.name,
          price: product.price.toDouble(),
        ),
    ];
  });

  @override
  Future<List<ExtraService>> extraServices() => _guarded(() async {
    final services = await _client.send(
      (api) => api.getAppCatalogApi().listServices(active: true),
    );
    return [
      for (final service in services)
        ExtraService(
          id: service.id,
          name: service.name,
          price: service.basePrice.toDouble(),
          hasVariants: service.hasVariants,
        ),
    ];
  });

  @override
  Future<List<Named>> sellers() => _guarded(() async {
    final professionals = await _client.send(
      (api) => api.getAppEmployeesApi().listProfessionals(),
    );
    return [
      for (final professional in professionals)
        (id: professional.id, name: professional.fullName),
    ];
  });

  @override
  Future<ExtraChoices> extraChoices(String serviceId) => _guarded(() async {
    final results = await Future.wait<Object>([
      _client.send((api) => api.getAppCatalogApi().getService(id: serviceId)),
      _client.send((api) => api.getAppEmployeesApi().listProfessionals()),
    ], eagerError: true);
    final service = results[0] as dto.ServiceResponse;
    return ExtraChoices(
      variants: [
        for (final variant in service.variants)
          if (variant.id != null && (variant.active ?? true))
            (id: variant.id!, name: variant.name),
      ],
      professionals: [
        for (final professional in results[1] as List<dto.ProfessionalResponse>)
          if (service.professionalIds.contains(professional.id))
            (id: professional.id, name: professional.fullName),
      ],
    );
  });

  @override
  Future<void> addExtraService(
    String saleId, {
    required String serviceId,
    required String professionalId,
    String? variantId,
  }) => _guarded(
    () => _client.send(
      (api) => api.getAppSaleFollowUpApi().addSaleExtraService(
        id: saleId,
        saleExtraServiceRequest: dto.SaleExtraServiceRequest(
          serviceId: serviceId,
          variantId: variantId,
          professionalId: professionalId,
        ),
      ),
    ),
  );

  @override
  Future<List<SaleClient>> searchClients(String text) => _guarded(() async {
    final page = await _client.send(
      (api) => api.getAppClientsApi().searchClients(search: text, size: 6),
    );
    return [
      for (final client in page.content)
        SaleClient(id: client.id, name: client.fullName, phone: client.phone),
    ];
  });

  @override
  Future<void> assignClient(String saleId, String? clientId) => _guarded(
    () => _client.send(
      (api) => clientId == null
          ? api.getAppSaleFollowUpApi().removeSaleClient(id: saleId)
          : api.getAppSaleFollowUpApi().assignSaleClient(
              id: saleId,
              saleClientRequest: dto.SaleClientRequest(clientId: clientId),
            ),
    ),
  );

  @override
  Future<void> update(
    String saleId,
    SaleContent content, {
    String? approvalPin,
  }) => _guarded(
    () => _client.send(
      (api) => api.getAppSalesApi().updateSale(
        id: saleId,
        saleUpdateRequest: dto.SaleUpdateRequest(
          products: [
            for (final product in content.products)
              dto.SaleProductLine(
                productId: product.productId,
                quantity: product.quantity,
                professionalId: product.professionalId,
                discount: _discountDto(product.discount),
              ),
          ],
          serviceDiscounts: [
            for (final MapEntry(key: lineId, value: discount)
                in content.serviceDiscounts.entries)
              dto.SaleServiceDiscount(
                appointmentLineId: lineId,
                discount: _discountDto(discount)!,
              ),
          ],
          discount: _discountDto(content.discount),
          creditToApply: content.credit,
          notes: content.notes,
          approvalPin: approvalPin,
        ),
      ),
    ),
  );

  static dto.Discount? _discountDto(SaleDiscount? discount) => discount == null
      ? null
      : dto.Discount(
          type: discount.percent
              ? dto.DiscountType.PERCENT
              : dto.DiscountType.AMOUNT,
          value: discount.value,
        );

  @override
  Future<DocumentOptions> documentOptions() => _guarded(() async {
    final options = await _client.send(
      (api) => api.getAppSalesApi().getSaleDocumentOptions(),
    );
    return DocumentOptions(
      types: [
        for (final type in options.documentTypes)
          SaleDocumentType(
            code: type.code,
            name: type.name,
            requiresTaxpayer: type.requiresBuyerTaxId,
            identityAbove: type.buyerIdRequiredAbove?.toDouble(),
            preferred: type.preferred,
          ),
      ],
      buyerTypes: [
        for (final type in options.buyerDocumentTypes)
          BuyerDocumentType(
            code: type.code,
            name: type.name,
            company: type.company,
            digitsOnly: type.digitsOnly,
          ),
      ],
    );
  });

  @override
  Future<BuyerHints> buyerHints(String clientId) => _guarded(() async {
    final client = await _client.send(
      (api) => api.getAppClientsApi().getClient(id: clientId),
    );
    final name = client.fullName?.trim() ?? '';
    final number = client.identityDocumentNumber?.trim() ?? '';
    // De los datos fiscales guardados, los que tiene por defecto; si no, los primeros.
    final fiscal =
        client.fiscalData
            .where((data) => data.isDefault ?? false)
            .firstOrNull ??
        client.fiscalData.firstOrNull;
    return BuyerHints(
      person: name.isEmpty && number.isEmpty
          ? null
          : Buyer(
              documentType: number.isEmpty ? null : client.identityDocumentType,
              documentNumber: number,
              name: name,
            ),
      taxpayer: fiscal == null
          ? null
          : Buyer(
              documentType: fiscal.documentType,
              documentNumber: fiscal.taxId.trim(),
              name: fiscal.legalName.trim(),
              address: fiscal.address?.trim() ?? '',
            ),
      email: client.email,
    );
  });

  @override
  Future<Sale> pay(
    String saleId,
    List<Payment> payments, {
    SaleDocument? document,
  }) => _guarded(() async {
    final buyer = document?.buyer;
    String? filled(String? text) => text == null || text.isEmpty ? null : text;
    final sale = await _client.send(
      (api) => api.getAppSalesApi().paySale(
        id: saleId,
        salePaymentRequest: dto.SalePaymentRequest(
          payments: [
            for (final payment in payments)
              dto.SalePaymentItem(
                paymentMethodId: payment.methodId,
                amount: payment.amount,
                cashReceived: payment.cashReceived,
              ),
          ],
          document: document == null
              ? null
              : dto.SaleDocumentRequest(
                  typeCode: document.typeCode,
                  buyerDocumentType: buyer != null && buyer.identified
                      ? buyer.documentType
                      : null,
                  buyerDocumentNumber: buyer != null && buyer.identified
                      ? buyer.documentNumber
                      : null,
                  buyerName: filled(buyer?.name),
                  buyerAddress: filled(buyer?.address),
                ),
        ),
      ),
    );
    return _sale(sale);
  });

  @override
  Future<Uint8List> ticket(String saleId, {TicketRoll? roll}) => _guarded(
    () => _client.send(
      (api) => api.getAppSalesApi().getSaleTicket(
        id: saleId,
        // Sin rollo, el servidor lo da en una hoja.
        format: switch (roll) {
          null => null,
          TicketRoll.mm58 => dto.TicketFormat.ROLL_58,
          TicketRoll.mm80 => dto.TicketFormat.ROLL_80,
        },
      ),
    ),
  );

  @override
  Future<TicketPrinter?> ticketPrinter() => _guarded(() async {
    final center = await _client.send(
      (api) => api.getAppCenterApi().getOwnCenter(),
    );
    final printer = center.ticketPrinter;
    return printer == null
        ? null
        : TicketPrinter(
            roll: switch (printer.paper) {
              dto.TicketPaper.ROLL_58 => TicketRoll.mm58,
              dto.TicketPaper.ROLL_80 => TicketRoll.mm80,
            },
            host: printer.host,
            printOnCharge: printer.printOnCharge,
          );
  });

  @override
  Future<TicketDelivery> sendTicket(String saleId, {String? email}) => _guarded(
    () async {
      final delivery = await _client.send(
        (api) => api.getAppSaleFollowUpApi().sendSaleTicket(
          id: saleId,
          ticketDeliveryRequest: email == null
              ? null
              : dto.TicketDeliveryRequest(email: email),
        ),
      );
      return TicketDelivery(recipient: delivery.recipient, sent: delivery.sent);
    },
  );

  @override
  Future<Uri> ticketWhatsapp(String saleId, {String? phone}) =>
      _guarded(() async {
        final notice = await _client.send(
          (api) => api.getAppSaleFollowUpApi().prepareSaleTicketWhatsapp(
            id: saleId,
            ticketWhatsappRequest: phone == null
                ? null
                : dto.TicketWhatsappRequest(phone: phone),
          ),
        );
        return Uri.parse(notice.whatsappUrl);
      });

  @override
  Future<List<SoldSale>> sessionSales(String sessionId) => _guarded(() async {
    final sales = await _client.send(
      (api) => api.getAppCashApi().listCashSessionSales(id: sessionId),
    );
    final branch = await _branches.main();
    return [
      for (final sale in sales)
        SoldSale(
          id: sale.id,
          number: sale.number,
          kind: switch (sale.kind) {
            dto.SaleKind.APPOINTMENT => SaleKind.appointment,
            dto.SaleKind.DEPOSIT => SaleKind.deposit,
            dto.SaleKind.QUICK_SALE => SaleKind.quick,
          },
          voided: sale.voided,
          soldAt: branch.wallClock(sale.soldAt),
          clientName: sale.clientName,
          currency: sale.currency,
          total: sale.total.toDouble(),
          items: sale.items,
          paymentMethods: sale.paymentMethods,
          soldByName: sale.soldByName,
          appointmentAt: switch (sale.appointmentStartsAt) {
            null => null,
            final at => branch.wallClock(at),
          },
          walkIn: sale.walkIn,
        ),
    ];
  });

  @override
  Future<void> voidSale(
    String saleId, {
    required String reason,
    String? refundMethodId,
    bool toCredit = false,
  }) => _guarded(
    () => _client.send(
      (api) => api.getAppSalesApi().voidSale(
        id: saleId,
        saleVoidRequest: dto.SaleVoidRequest(
          reason: reason,
          refund: refundMethodId == null && !toCredit
              ? null
              : dto.RefundRequest(
                  toCredit: toCredit,
                  paymentMethodId: toCredit ? null : refundMethodId,
                ),
        ),
      ),
    ),
  );

  @override
  Future<Deposit?> depositOf(String appointmentId) async {
    try {
      final deposit = await _client.send(
        (api) => api.getAppSalesApi().getAppointmentDeposit(id: appointmentId),
      );
      return _deposit(deposit);
    } on ApiRejection catch (rejection) {
      if (rejection.code == _noDeposit) {
        return null;
      }
      throw CashFailure(
        _reasons[rejection.code] ?? CashFailureReason.unexpected,
      );
    } on ApiUnreachable {
      throw const CashFailure(CashFailureReason.unreachable);
    } on ApiFailure {
      throw const CashFailure(CashFailureReason.unexpected);
    }
  }

  @override
  Future<List<UndecidedDeposit>> undecidedDeposits() => _guarded(() async {
    final undecided = await _client.send(
      (api) => api.getAppSalesApi().listUndecidedDeposits(),
    );
    final branch = await _branches.main();
    return [
      for (final one in undecided)
        UndecidedDeposit(
          appointmentId: one.deposit.appointmentId,
          clientName: one.clientName,
          appointmentAt: branch.wallClock(one.appointmentStartsAt),
          ending: switch (one.appointmentEnding) {
            dto.DepositAppointmentEnding.CANCELLED_BY_CLIENT =>
              AppointmentEnding.cancelledByClient,
            dto.DepositAppointmentEnding.CANCELLED_BY_CENTER =>
              AppointmentEnding.cancelledByCenter,
            dto.DepositAppointmentEnding.NO_SHOW => AppointmentEnding.noShow,
            dto.DepositAppointmentEnding.NOT_PERFORMED =>
              AppointmentEnding.notPerformed,
          },
          amount: one.deposit.amount.toDouble(),
          currency: one.deposit.currency,
        ),
    ];
  });

  @override
  Future<Deposit> resolveDeposit(
    String depositId, {
    String? refundMethodId,
    bool toCredit = false,
  }) => _guarded(() async {
    final deposit = await _client.send(
      (api) => api.getAppSalesApi().resolveDeposit(
        id: depositId,
        refundRequest: dto.RefundRequest(
          toCredit: toCredit,
          paymentMethodId: toCredit ? null : refundMethodId,
        ),
      ),
    );
    return _deposit(deposit);
  });

  static Deposit _deposit(dto.DepositResponse deposit) => Deposit(
    id: deposit.id,
    amount: deposit.amount.toDouble(),
    currency: deposit.currency,
    state: switch (deposit.status) {
      dto.DepositStatus.COLLECTED => DepositState.held,
      dto.DepositStatus.APPLIED => DepositState.applied,
      dto.DepositStatus.REFUNDED => DepositState.refunded,
      dto.DepositStatus.RETAINED => DepositState.retained,
      dto.DepositStatus.CREDITED => DepositState.credited,
    },
  );

  @override
  Future<List<PastSession>> history() => _guarded(() async {
    final branch = await _branches.main();
    final today = branch.now();
    final sessions = await _client.send(
      (api) => api.getAppCashApi().listCashSessions(
        from: Branch.dateText(today.subtract(const Duration(days: 30))),
        to: Branch.dateText(today),
      ),
    );
    return [
      for (final session in [
        ...sessions,
      ]..sort((a, b) => b.openedAt.compareTo(a.openedAt)))
        PastSession(
          id: session.id,
          open: session.open,
          currency: session.currency,
          openedAt: branch.wallClock(session.openedAt),
          closedAt: switch (session.closedAt) {
            null => null,
            final closedAt => branch.wallClock(closedAt),
          },
          openingFloat: session.openingFloat.toDouble(),
          expectedCash: session.expectedCash?.toDouble(),
          countedCash: session.countedCash?.toDouble(),
          difference: session.difference?.toDouble(),
        ),
    ];
  });

  @override
  Future<SessionDetail> sessionDetail(String sessionId) => _guarded(() async {
    final session = await _client.send(
      (api) => api.getAppCashApi().getCashSession(id: sessionId),
    );
    final branch = await _branches.main();
    return SessionDetail(
      byMethod: [
        for (final method in session.byMethod)
          MethodTotal(
            name: method.name,
            net: method.net.toDouble(),
            fee: method.fee.toDouble(),
          ),
      ],
      movements: [
        for (final movement in session.movements)
          SessionMovement(
            incoming: movement.type == dto.CashMovementType.IN,
            amount: movement.amount.toDouble(),
            reason: movement.reason,
            at: branch.wallClock(movement.occurredAt),
            recordedBy: movement.recordedByName,
          ),
      ],
      sales: session.sales,
      notes: session.closingNotes,
    );
  });

  @override
  Future<Set<String>> refundedLines(String saleId) => _guarded(() async {
    final refunds = await _client.send(
      (api) => api.getAppSaleFollowUpApi().listSaleRefunds(id: saleId),
    );
    return {
      for (final refund in refunds)
        for (final line in refund.lines) line.saleLineId,
    };
  });

  @override
  Future<SaleRefund> refundLines(
    String saleId, {
    required List<String> lineIds,
    required String reason,
    String? refundMethodId,
    bool toCredit = false,
  }) => _guarded(() async {
    final refund = await _client.send(
      (api) => api.getAppSaleFollowUpApi().refundSaleLines(
        id: saleId,
        saleRefundRequest: dto.SaleRefundRequest(
          lineIds: lineIds,
          reason: reason,
          refund: refundMethodId == null && !toCredit
              ? null
              : dto.RefundRequest(
                  toCredit: toCredit,
                  paymentMethodId: toCredit ? null : refundMethodId,
                ),
        ),
      ),
    );
    return SaleRefund(
      currency: refund.currency,
      moneyRefunded: refund.moneyRefunded.toDouble(),
      creditAdded: refund.creditAdded.toDouble(),
    );
  });

  Future<CashSession> _session(dto.CashSessionResponse session) async {
    final branch = await _branches.main();
    final openedAt = branch.wallClock(session.openedAt);
    final now = branch.now();
    return CashSession(
      id: session.id,
      currency: session.currency,
      openedAt: openedAt,
      openedToday:
          openedAt.year == now.year &&
          openedAt.month == now.month &&
          openedAt.day == now.day,
      openingFloat: session.openingFloat.toDouble(),
      expectedCash: session.expectedCash.toDouble(),
      breakdown: CashBreakdown(
        charged: session.cashBreakdown.charged.toDouble(),
        refunded: session.cashBreakdown.refunded.toDouble(),
        movedIn: session.cashBreakdown.movedIn.toDouble(),
        movedOut: session.cashBreakdown.movedOut.toDouble(),
      ),
      byMethod: [
        for (final method in session.byMethod)
          MethodTotal(name: method.name, net: method.net.toDouble()),
      ],
    );
  }

  /// A nombre de quién va un comprobante; `null` si no se pusieron sus datos.
  static Buyer? _buyerOf(dto.FiscalDocumentResponse document) =>
      document.buyerName == null && document.buyerDocumentNumber == null
      ? null
      : Buyer(
          documentType: document.buyerDocumentType,
          documentNumber: document.buyerDocumentNumber ?? '',
          name: document.buyerName ?? '',
          address: document.buyerAddress ?? '',
        );

  static Sale _sale(dto.SaleResponse sale) => Sale(
    id: sale.id,
    number: sale.number,
    clientId: sale.client?.id,
    clientName: sale.client?.fullName,
    currency: sale.currency,
    lines: [
      for (final line in sale.lines)
        SaleLine(
          id: line.id,
          description: line.description,
          total: line.total.toDouble(),
          discounted: line.discountAmount.toDouble(),
          appointmentLineId: line.appointmentLineId,
          productId: line.productId,
          professionalId: line.professionalId,
          quantity: line.quantity.toDouble(),
          ownDiscount: line.lineDiscount.toDouble(),
        ),
    ],
    discount: switch (sale.discount) {
      null => null,
      final discount when discount.type == dto.DiscountType.PERCENT =>
        SaleDiscount.percent(discount.value.toDouble()),
      final discount => SaleDiscount.amount(discount.value.toDouble()),
    },
    discountTotal: sale.discountTotal.toDouble(),
    needsApproval: sale.needsApproval,
    // Las notas de crédito que la anulan no son lo que se pidió al cobrar.
    documents: [
      for (final document in sale.documents)
        if (document.creditedDocumentId == null)
          ChargedDocument(
            typeName: document.typeName,
            buyer: _buyerOf(document),
          ),
    ],
    notes: sale.notes,
    taxBase: sale.taxBase.toDouble(),
    taxAmount: sale.taxAmount.toDouble(),
    total: sale.total.toDouble(),
    depositApplied: sale.depositApplied.toDouble(),
    creditApplied: sale.creditApplied.toDouble(),
    availableCredit: sale.availableCredit.toDouble(),
    balanceDue: sale.balanceDue.toDouble(),
    paid: sale.status == dto.SaleStatus.COMPLETED,
    voided: sale.status == dto.SaleStatus.VOIDED,
    deposit: sale.kind == dto.SaleKind.DEPOSIT,
    // Lo cobrado menos lo devuelto, en céntimos.
    charged: fromCents(
      sale.payments.fold<int>(
        0,
        (sum, payment) =>
            sum +
            (payment.direction == dto.PaymentDirection.CHARGE ? 1 : -1) *
                toCents(payment.amount.toDouble()),
      ),
    ),
    changeGiven: sale.changeGiven.toDouble(),
  );

  Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const CashFailure(CashFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw CashFailure(
        _reasons[rejection.code] ?? CashFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const CashFailure(CashFailureReason.unexpected);
    }
  }
}
