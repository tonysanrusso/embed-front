import '../domain/model/undecided_deposit.dart';

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/printing/ticket_printing.dart';
import '../domain/model/cash_history.dart';
import '../domain/model/cash_session.dart';
import '../domain/model/deposit.dart';
import '../domain/model/payment_method.dart';
import '../domain/model/pending_charge.dart';
import '../domain/model/product.dart';
import '../domain/model/sale.dart';
import '../domain/model/sale_extras.dart';
import '../domain/model/sale_document.dart';
import '../domain/model/sale_origin.dart';
import '../domain/model/sold_sale.dart';
import '../domain/model/ticket_printer.dart';
import '../domain/port/cash_gateway.dart';

// Puerto de la caja. Quién lo implementa se decide en la raíz de composición
// (lib/app/composition.dart), y los tests ponen su doble.

final cashGatewayProvider = Provider<CashGateway>(
  (ref) => throw UnimplementedError('cashGatewayProvider sin implementación'),
);

/// La caja abierta, o `null` si está cerrada.
final cashSessionProvider = FutureProvider.autoDispose<CashSession?>(
  (ref) => ref.watch(cashGatewayProvider).current(),
);

/// Las citas con algo por cobrar.
final pendingChargesProvider = FutureProvider.autoDispose<List<PendingCharge>>(
  (ref) => ref.watch(cashGatewayProvider).pending(),
);

/// Los adelantos de citas canceladas de los que nadie ha decidido aún: si se sale de su
/// pantalla sin elegir, aquí siguen.
final undecidedDepositsProvider =
    FutureProvider.autoDispose<List<UndecidedDeposit>>(
      (ref) => ref.watch(cashGatewayProvider).undecidedDeposits(),
    );

/// Los métodos de pago que el centro acepta.
final paymentMethodsProvider = FutureProvider.autoDispose<List<PaymentMethod>>(
  (ref) => ref.watch(cashGatewayProvider).paymentMethods(),
);

/// La venta que se cobra: la de una cita o su adelanto, que prepara el servidor, o una
/// venta rápida.
final saleProvider = FutureProvider.autoDispose.family<Sale, SaleOrigin>((
  ref,
  origin,
) {
  final gateway = ref.watch(cashGatewayProvider);
  if (origin.bySaleId) {
    return gateway.sale(origin.id);
  }
  return origin.deposit
      ? gateway.depositSaleOf(origin.id)
      : gateway.saleOf(origin.id);
});

/// Los servicios que se pueden añadir a un cobro porque se hicieron sin estar reservados.
final extraServicesProvider = FutureProvider.autoDispose<List<ExtraService>>(
  (ref) => ref.watch(cashGatewayProvider).extraServices(),
);

/// Quiénes pueden haber vendido un producto.
final sellersProvider = FutureProvider.autoDispose<List<Named>>(
  (ref) => ref.watch(cashGatewayProvider).sellers(),
);

/// Las variantes de un servicio y quién lo hace, para añadirlo a un cobro.
final extraChoicesProvider = FutureProvider.autoDispose
    .family<ExtraChoices, String>(
      (ref, serviceId) =>
          ref.watch(cashGatewayProvider).extraChoices(serviceId),
    );

/// Las fichas que casan con lo que se busca, para poner una venta a su nombre.
final saleClientsProvider = FutureProvider.autoDispose
    .family<List<SaleClient>, String>(
      (ref, text) => ref.watch(cashGatewayProvider).searchClients(text),
    );

/// Los productos que el centro vende.
final productsProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) => ref.watch(cashGatewayProvider).products(),
);

/// Los comprobantes que el centro puede dar al cobrar.
final documentOptionsProvider = FutureProvider.autoDispose<DocumentOptions>(
  (ref) => ref.watch(cashGatewayProvider).documentOptions(),
);

/// Lo que ya se sabe de la clienta de una venta para su comprobante; nada si es de paso.
final buyerHintsProvider = FutureProvider.autoDispose
    .family<BuyerHints, SaleOrigin>((ref, origin) async {
      final gateway = ref.watch(cashGatewayProvider);
      final clientId = await ref.watch(
        saleProvider(origin).selectAsync((sale) => sale.clientId),
      );
      return clientId == null
          ? const BuyerHints()
          : gateway.buyerHints(clientId);
    });

/// El ticket de una venta cobrada, en PDF, para verlo.
final saleTicketProvider = FutureProvider.autoDispose.family<Uint8List, String>(
  (ref, saleId) => ref.watch(cashGatewayProvider).ticket(saleId),
);

/// La impresora de tickets del centro, si este dispositivo puede imprimir en ella; `null`
/// si el centro no tiene, o si desde aquí no se llega a la que tiene.
final ticketPrinterProvider = FutureProvider.autoDispose<TicketPrinter?>((
  ref,
) async {
  final printer = await ref.watch(cashGatewayProvider).ticketPrinter();
  return printer != null &&
          ref.watch(ticketPrintingProvider).reaches(printer.host)
      ? printer
      : null;
});

/// Las ventas cobradas en una caja.
final sessionSalesProvider = FutureProvider.autoDispose
    .family<List<SoldSale>, String>(
      (ref, sessionId) =>
          ref.watch(cashGatewayProvider).sessionSales(sessionId),
    );

/// El adelanto cobrado de una cita, o `null` si no tiene.
final appointmentDepositProvider = FutureProvider.autoDispose
    .family<Deposit?, String>(
      (ref, appointmentId) =>
          ref.watch(cashGatewayProvider).depositOf(appointmentId),
    );

/// Las cajas de los últimos treinta días.
final cashHistoryProvider = FutureProvider.autoDispose<List<PastSession>>(
  (ref) => ref.watch(cashGatewayProvider).history(),
);

/// Lo que pasó en una caja.
final sessionDetailProvider = FutureProvider.autoDispose
    .family<SessionDetail, String>(
      (ref, sessionId) =>
          ref.watch(cashGatewayProvider).sessionDetail(sessionId),
    );

/// Las líneas de una venta que ya se han devuelto.
final refundedLinesProvider = FutureProvider.autoDispose
    .family<Set<String>, String>(
      (ref, saleId) => ref.watch(cashGatewayProvider).refundedLines(saleId),
    );
