import 'dart:convert';
import 'dart:io';

import 'package:embed_staff/core/api/api_client.dart';
import 'package:embed_staff/core/api/branch_directory.dart';
import 'package:embed_staff/features/access/data/access_api_gateway.dart';
import 'package:embed_staff/features/agenda/data/agenda_api_gateway.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_action.dart';
import 'package:embed_staff/features/booking/data/booking_api_gateway.dart';
import 'package:embed_staff/features/cash/data/cash_api_gateway.dart';
import 'package:embed_staff/features/cash/domain/model/cash_failure.dart';
import 'package:embed_staff/features/cash/domain/model/deposit.dart';
import 'package:embed_staff/features/cash/domain/model/payment.dart';
import 'package:embed_staff/features/cash/domain/model/sale_content.dart';
import 'package:embed_staff/features/cash/domain/model/sale_document.dart';
import 'package:embed_staff/features/cash/domain/model/sale_origin.dart';
import 'package:embed_staff/features/clients/data/clients_api_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/live_booking.dart';

/// La caja contra el back real del entorno local, como recepción.
///
/// No forma parte de `flutter test`: necesita el back en el 8081 y los datos de ejemplo de
/// embed-back cargados. Cobra de verdad una cita de la clienta de las pruebas, así que cada
/// ejecución deja una cita finalizada y pagada, con su venta y una factura pendiente de
/// número. Si la caja estaba cerrada la
/// abre y la vuelve a cerrar; si estaba abierta, la deja como estaba.
///
///     flutter test integration/cash_live_test.dart
void main() {
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final deviceToken =
      (sample['device'] as Map<String, dynamic>)['token'] as String;
  final pins = sample['pins'] as Map<String, dynamic>;

  test('recepción abre la caja, anota efectivo, cobra una cita con factura y cierra', () async {
    final client = ApiClient(baseUrl: sample['api'] as String);
    addTearDown(client.close);
    final access = AccessApiGateway(client);
    final employees = (await access.pinRoster(deviceToken: deviceToken))
        .employees;
    await access.loginWithPin(
      deviceToken: deviceToken,
      employeeId: employees.firstWhere((e) => e.fullName == 'Rosa Mendoza').id,
      pin: pins['Rosa Mendoza'] as String,
    );
    final branches = BranchDirectory(client);
    final cash = CashApiGateway(client, branches);
    final agenda = AgendaApiGateway(client, branches);
    final booking = BookingApiGateway(client, branches);
    final clients = ClientsApiGateway(client, branches);

    // Si estaba cerrada se abre con S/ 100 de fondo; al final se deja como estaba.
    final found = await cash.current();
    final opened = found == null;
    if (opened) {
      final session = await cash.open(100);
      expect(session.openingFloat, 100);
      expect(session.expectedCash, 100);
      expect(session.currency, 'PEN');
    }
    // Una caja abierta no se abre otra vez.
    await expectLater(
      cash.open(50),
      throwsA(
        isA<CashFailure>().having(
          (failure) => failure.reason,
          'motivo',
          CashFailureReason.alreadyOpen,
        ),
      ),
    );

    // Una entrada de efectivo sube lo que debería haber en el cajón.
    final before = (await cash.current())!;
    await cash.addMovement(
      incoming: true,
      amount: 20,
      reason: 'Prueba automática: cambio',
    );
    expect((await cash.current())!.expectedCash, before.expectedCash + 20);

    final methods = await cash.paymentMethods();
    final inCash = methods.firstWhere((method) => method.cash);
    final other = methods.firstWhere((method) => method.takesOperationNumber);

    // El centro da boleta, que es la que sale elegida, y factura; a quien compra se le
    // identifica con un documento de persona o con el de contribuyente.
    final options = await cash.documentOptions();
    expect(options.preferred!.code, 'BOLETA');
    expect(options.preferred!.identityAbove, 700);
    final invoice = options.types.singleWhere((type) => type.requiresTaxpayer);
    expect(invoice.code, 'FACTURA');
    expect(options.buyerTypesFor(BuyerNeed.taxpayer).single.code, 'RUC');
    expect(
      options.buyerTypesFor(BuyerNeed.identity).map((type) => type.code),
      contains('DNI'),
    );

    // La clienta de las pruebas viene a una manicura: llega, se le hace y se le cobra.
    final clientId = (await clients.duplicates('+51900000099')).single.id;
    final note = 'Prueba automática de la caja · ${DateTime.now()}';
    final (:day, professional: _) = await bookService(
      booking,
      agenda,
      serviceName: 'Manicure semipermanente',
      clientId: clientId,
      note: note,
    );
    Future<AgendaAppointment> booked() async =>
        (await agenda.loadDay(day)).appointments
            .singleWhere((appointment) => appointment.notes == note);
    final appointment = await booked();
    final line = appointment.services.single;
    await agenda.act(appointment.id, VisitAction.arrive);
    await agenda.startService(
      appointment.id,
      line.lineId,
      alertsAcknowledged: true,
    );
    await agenda.finishService(appointment.id, line.lineId);

    // Sale entre lo que hay por cobrar, con todo finalizado y su importe entero.
    final charge = (await cash.pending()).singleWhere(
      (charge) => charge.appointmentId == appointment.id,
    );
    expect(charge.allFinished, isTrue);
    expect(charge.due, appointment.total);
    expect(charge.clientName, 'Prueba Automática de Clientas');

    // La venta la calcula el servidor: una línea, base más impuesto, y todo por cobrar.
    final sale = await cash.saleOf(appointment.id);
    expect(sale.paid, isFalse);
    expect(sale.lines.single.description, contains('Manicure'));
    expect(sale.total, appointment.total);
    expect(sale.taxBase + sale.taxAmount, closeTo(sale.total, 0.001));
    expect(sale.balanceDue, sale.total);

    // De la clienta de las pruebas solo se sabe el nombre, y no tiene saldo a favor: no
    // puede usar ninguno.
    final hints = await cash.buyerHints(sale.clientId!);
    expect(hints.person!.name, 'Prueba Automática de Clientas');
    expect(hints.person!.identified, isFalse);
    expect(hints.taxpayer, isNull);
    expect(sale.availableCredit, 0);
    expect(sale.usableCredit, 0);
    Matcher failsFor(CashFailureReason reason) => throwsA(
      isA<CashFailure>().having((failure) => failure.reason, 'motivo', reason),
    );
    await expectLater(
      cash.update(sale.id, sale.content.withCredit(5)),
      failsFor(CashFailureReason.outdated),
    );

    // Recepción le hace la mitad de descuento: pasa del límite del centro, así que la
    // venta queda con él pero sin poder cobrarse.
    await cash.update(
      sale.id,
      sale.content.withDiscount(const SaleDiscount.percent(50)),
    );
    final discounted = await cash.saleOf(appointment.id);
    expect(discounted.discount, const SaleDiscount.percent(50));
    expect(discounted.discountTotal, closeTo(sale.total / 2, 0.01));
    expect(discounted.total, closeTo(sale.total / 2, 0.01));
    expect(discounted.lines.single.gross, sale.total);
    expect(discounted.needsApproval, isTrue);
    await expectLater(
      cash.pay(sale.id, [
        Payment(methodId: inCash.id, amount: discounted.balanceDue),
      ]),
      failsFor(CashFailureReason.outdated),
    );

    // El PIN de recepción no lo aprueba; el de la dueña, sí.
    await expectLater(
      cash.update(
        sale.id,
        discounted.content,
        approvalPin: pins['Rosa Mendoza'] as String,
      ),
      failsFor(CashFailureReason.approvalDenied),
    );
    await cash.update(
      sale.id,
      discounted.content,
      approvalPin: pins['Valeria Quispe'] as String,
    );
    final approved = await cash.saleOf(appointment.id);
    expect(approved.needsApproval, isFalse);
    expect(approved.discount, const SaleDiscount.percent(50));

    // Un descuento mayor que la venta no entra. Y al quitarlo, la venta vuelve a ser la
    // que era.
    await expectLater(
      cash.update(
        sale.id,
        approved.content.withDiscount(SaleDiscount.amount(sale.total + 1)),
      ),
      failsFor(CashFailureReason.discountInvalid),
    );
    await cash.update(sale.id, approved.content.withDiscount(null));
    final untouched = await cash.saleOf(appointment.id);
    expect(untouched.id, sale.id);
    expect(untouched.discount, isNull);
    expect(untouched.discountTotal, 0);
    expect(untouched.lines.single.description, sale.lines.single.description);
    expect(untouched.balanceDue, sale.total);

    // Un descuento solo para ese servicio: sale en su línea y en el total, y al quitarlo
    // la venta vuelve a ser la que era.
    final serviceLine = untouched.lines.single.appointmentLineId!;
    await cash.update(
      sale.id,
      untouched.content.withServiceDiscount(
        serviceLine,
        const SaleDiscount.percent(10),
      ),
    );
    final lineOff = await cash.saleOf(appointment.id);
    expect(lineOff.discount, isNull);
    expect(lineOff.lines.single.ownDiscount, closeTo(sale.total / 10, 0.01));
    expect(lineOff.discountTotal, closeTo(sale.total / 10, 0.01));
    expect(lineOff.lines.single.gross, sale.total);
    expect(lineOff.total, closeTo(sale.total * 0.9, 0.01));
    await cash.update(
      sale.id,
      lineOff.content.withServiceDiscount(serviceLine, null),
    );
    final lineBack = await cash.saleOf(appointment.id);
    expect(lineBack.discountTotal, 0);
    expect(lineBack.balanceDue, sale.total);

    // Un pago que no suma lo que se debe se rechaza, y se distingue.
    await expectLater(
      cash.pay(sale.id, [
        Payment(methodId: inCash.id, amount: sale.balanceDue - 1),
      ]),
      throwsA(
        isA<CashFailure>().having(
          (failure) => failure.reason,
          'motivo',
          CashFailureReason.invalidPayment,
        ),
      ),
    );

    // Repartido entre dos métodos: veinte con el otro y el resto en efectivo, con diez
    // de más. Una factura con un RUC mal formado no vale, y se distingue.
    final payments = [
      Payment(
        methodId: inCash.id,
        amount: sale.balanceDue - 20,
        cashReceived: sale.balanceDue - 10,
      ),
      Payment(methodId: other.id, amount: 20, operationNumber: 'PRUEBA-1'),
    ];
    SaleDocument toCompany(String taxId) => SaleDocument(
      typeCode: invoice.code,
      buyer: Buyer(
        documentType: 'RUC',
        documentNumber: taxId,
        name: 'Pruebas Automáticas SAC',
        address: 'Av. de las Pruebas 123',
      ),
    );
    await expectLater(
      cash.pay(sale.id, payments, document: toCompany('123')),
      throwsA(
        isA<CashFailure>().having(
          (failure) => failure.reason,
          'motivo',
          CashFailureReason.buyerInvalid,
        ),
      ),
    );

    // Con el RUC bien, se cobra y el servidor devuelve el vuelto.
    final beforePay = (await cash.current())!;
    final paid = await cash.pay(
      sale.id,
      payments,
      document: toCompany('20123456789'),
    );
    expect(paid.paid, isTrue);
    expect(paid.changeGiven, 10);
    expect(paid.balanceDue, 0);

    // Ya no está por cobrar, el cajón tiene lo cobrado y la agenda la da por pagada.
    expect(
      (await cash.pending()).any(
        (charge) => charge.appointmentId == appointment.id,
      ),
      isFalse,
    );
    final afterPay = (await cash.current())!;
    // Al cajón solo llega lo cobrado en efectivo.
    expect(afterPay.expectedCash, beforePay.expectedCash + sale.total - 20);
    expect((await booked()).payment, PaymentStatus.paid);
    expect((await cash.saleOf(appointment.id)).paid, isTrue);

    // Su ticket es un PDF. Sin email en la ficha ni escrito no hay a dónde enviarlo; con
    // uno, el servidor dice a quién va y si el correo ha salido.
    final ticket = await cash.ticket(sale.id);
    expect(String.fromCharCodes(ticket.take(4)), '%PDF');
    await expectLater(
      cash.sendTicket(sale.id),
      failsFor(CashFailureReason.emailMissing),
    );
    final delivery = await cash.sendTicket(
      sale.id,
      email: 'prueba@example.com',
    );
    expect(delivery.recipient, 'prueba@example.com');

    // Su factura espera el número: dice de qué venta es, a nombre de quién y cuándo se
    // cobró, en la hora de la sede.
    final waiting = await cash.pendingDocuments();
    final document = waiting.singleWhere(
      (document) => document.saleId == sale.id,
    );
    expect(document.typeName, 'Factura');
    expect(document.total, sale.total);
    expect(document.buyer!.documentType, 'RUC');
    expect(document.buyer!.documentNumber, '20123456789');
    expect(document.buyer!.name, 'Pruebas Automáticas SAC');
    final today = (await agenda.now()).day;
    expect(document.createdAt.day, today.day);

    // Se anota su serie y su número, y deja de estar pendiente. Ese número ya no vale
    // para otra factura de la misma serie, y un comprobante anotado no se anota otra vez.
    final number = '${DateTime.now().millisecondsSinceEpoch}';
    await cash.registerNumber(document.id, series: 'FT01', number: number);
    final left = await cash.pendingDocuments();
    expect(left.any((other) => other.id == document.id), isFalse);
    await expectLater(
      cash.registerNumber(document.id, series: 'FT01', number: '${number}9'),
      failsFor(CashFailureReason.outdated),
    );
    final another = left
        .where((other) => other.typeName == 'Factura')
        .firstOrNull;
    if (another != null) {
      await expectLater(
        cash.registerNumber(another.id, series: 'ft01', number: number),
        failsFor(CashFailureReason.numberTaken),
      );
    }

    // La caja de hoy es la primera del historial, aún abierta y sin arqueo, y su detalle
    // trae lo cobrado con cada método, la entrada de efectivo y cuántas ventas lleva.
    final history = await cash.history();
    final current = history.first;
    expect(current.id, afterPay.id);
    expect(current.open, isTrue);
    expect(current.closedAt, isNull);
    expect(current.difference, isNull);
    for (final (index, session) in history.indexed.skip(1)) {
      expect(session.openedAt.isBefore(history[index - 1].openedAt), isTrue);
    }
    final detail = await cash.sessionDetail(current.id);
    expect(detail.byMethod.map((method) => method.name), contains(inCash.name));
    expect(
      detail.movements.any(
        (movement) =>
            movement.incoming &&
            movement.amount == 20 &&
            movement.reason == 'Prueba automática: cambio',
      ),
      isTrue,
    );
    expect(detail.sales, greaterThan(0));
    // Si esta prueba abrió la caja, la cierra contando justo lo esperado: cuadra.
    if (opened) {
      final closing = await cash.close(countedCash: afterPay.expectedCash);
      expect(closing.difference, 0);
      expect(await cash.current(), isNull);
    }
  });

  test(
    'una venta rápida se cobra y la dueña devuelve una parte y la anula',
    () async {
      final client = ApiClient(baseUrl: sample['api'] as String);
      addTearDown(client.close);
      final access = AccessApiGateway(client);
      final employees = (await access.pinRoster(deviceToken: deviceToken))
          .employees;
      await access.loginWithPin(
        deviceToken: deviceToken,
        employeeId: employees
            .firstWhere((e) => e.fullName == 'Rosa Mendoza')
            .id,
        pin: pins['Rosa Mendoza'] as String,
      );
      final cash = CashApiGateway(client, BranchDirectory(client));
      final opened = await cash.current() == null;
      if (opened) {
        await cash.open(100);
      }

      // El centro vende cuatro productos, y el servidor los da con su precio.
      final products = await cash.products();
      expect(products, hasLength(4));
      final serum = products.singleWhere(
        (product) => product.name == 'Sérum de vitamina C',
      );
      final micellar = products.singleWhere(
        (product) => product.name == 'Agua micelar 400 ml',
      );
      expect(serum.price, 140);

      // Nace vacía, sin cita ni ficha.
      final empty = await cash.openQuickSale();
      expect(empty.lines, isEmpty);
      expect(empty.total, 0);
      expect(empty.clientId, isNull);
      expect(empty.paid, isFalse);

      // Dos sérums y un agua micelar: el servidor pone los precios y el total.
      await cash.update(empty.id, empty.content.withProduct(serum.id, 2));
      final one = await cash.sale(empty.id);
      expect(one.lines.single.productId, serum.id);
      expect(one.lines.single.quantity, 2);
      expect(one.lines.single.gross, 280);
      expect(one.total, 280);
      await cash.update(one.id, one.content.withProduct(micellar.id, 1));
      final two = await cash.sale(empty.id);
      expect(two.lines, hasLength(2));
      expect(two.total, 335);
      expect(two.balanceDue, 335);

      // Cambiar una cantidad no toca el otro producto, y a cero se quita.
      await cash.update(two.id, two.content.withProduct(serum.id, 1));
      final fewer = await cash.sale(empty.id);
      expect(fewer.total, 195);
      expect(fewer.lines.map((line) => line.productId), {
        serum.id,
        micellar.id,
      });
      await cash.update(fewer.id, fewer.content.withProduct(micellar.id, 0));
      final last = await cash.sale(empty.id);
      expect(last.lines.single.productId, serum.id);
      expect(last.total, 140);

      // Otra venta, vacía, se descarta sin cobrar, y descartada ya no admite cambios.
      final dropped = await cash.openQuickSale();

      // Una venta sin ficha puede pasar a ser de alguien: se le busca y se le pone. Y ya
      // con ficha, no cambia de ficha.
      final owner = (await cash.searchClients('900000099')).single;
      await cash.assignClient(dropped.id, owner.id);
      expect((await cash.sale(dropped.id)).clientId, owner.id);
      await expectLater(
        cash.assignClient(dropped.id, owner.id),
        throwsA(isA<CashFailure>()),
      );

      // Los servicios que se pueden añadir a un cobro, con quién hace cada uno. A una
      // venta rápida no se le añaden: no tiene cita.
      final extras = await cash.extraServices();
      expect(extras, isNotEmpty);
      final extra = extras.firstWhere((service) => !service.hasVariants);
      final choices = await cash.extraChoices(extra.id);
      expect(choices.variants, isEmpty);
      expect(choices.professionals, isNotEmpty);
      await expectLater(
        cash.addExtraService(
          dropped.id,
          serviceId: extra.id,
          professionalId: choices.professionals.first.id,
        ),
        throwsA(isA<CashFailure>()),
      );

      await cash.discard(dropped.id);
      Matcher failsFor(CashFailureReason reason) => throwsA(
        isA<CashFailure>().having(
          (failure) => failure.reason,
          'motivo',
          reason,
        ),
      );
      await expectLater(
        cash.update(dropped.id, last.content),
        failsFor(CashFailureReason.outdated),
      );

      // Con el sérum y, otra vez, el agua micelar, se cobra con un método que no pasa por
      // el cajón.
      await cash.update(last.id, last.content.withProduct(micellar.id, 1));
      final both = await cash.sale(last.id);
      final methods = await cash.paymentMethods();
      final other = methods.firstWhere((method) => method.takesOperationNumber);
      final paid = await cash.pay(last.id, [
        Payment(methodId: other.id, amount: both.balanceDue),
      ]);
      expect(paid.paid, isTrue);
      expect(paid.charged, 195);
      expect(paid.voided, isFalse);
      expect(await cash.refundedLines(last.id), isEmpty);

      // Sale la primera entre las ventas de la caja; la descartada no sale.
      final session = (await cash.current())!;
      final sold = await cash.sessionSales(session.id);
      expect(sold.first.id, last.id);
      expect(sold.first.kind, SaleKind.quick);
      expect(sold.first.voided, isFalse);
      expect(sold.first.clientName, isNull);
      expect(sold.first.total, 195);
      expect(sold.any((sale) => sale.id == dropped.id), isFalse);

      // Recepción no anula. La dueña sí, con su motivo: el dinero vuelve con el mismo
      // método y la venta queda anulada, sin nada cobrado.
      await expectLater(
        cash.voidSale(last.id, reason: 'Prueba', refundMethodId: other.id),
        throwsA(isA<CashFailure>()),
      );
      final ownerClient = ApiClient(baseUrl: sample['api'] as String);
      addTearDown(ownerClient.close);
      await AccessApiGateway(ownerClient).loginWithPin(
        deviceToken: deviceToken,
        employeeId: employees
            .firstWhere((e) => e.fullName == 'Valeria Quispe')
            .id,
        pin: pins['Valeria Quispe'] as String,
      );
      final ownerCash = CashApiGateway(
        ownerClient,
        BranchDirectory(ownerClient),
      );

      // Devuelve el agua micelar: una línea entera, con su motivo, y el dinero vuelve con
      // el mismo método. La venta sigue cobrada, con esa línea marcada como devuelta.
      final micellarLine = paid.lines
          .singleWhere((line) => line.productId == micellar.id)
          .id;
      await expectLater(
        cash.refundLines(
          last.id,
          lineIds: [micellarLine],
          reason: 'Prueba',
          refundMethodId: other.id,
        ),
        throwsA(isA<CashFailure>()),
      );
      final refund = await ownerCash.refundLines(
        last.id,
        lineIds: [micellarLine],
        reason: 'Prueba automática: devolución',
        refundMethodId: other.id,
      );
      expect(refund.moneyRefunded, 55);
      expect(refund.creditAdded, 0);
      expect(await cash.refundedLines(last.id), {micellarLine});
      final partly = await cash.sale(last.id);
      expect(partly.paid, isTrue);
      expect(partly.charged, 140);
      // Lo que queda no se devuelve así: sería la venta entera, y para eso se anula.
      await expectLater(
        ownerCash.refundLines(
          last.id,
          lineIds: [
            paid.lines.singleWhere((line) => line.productId == serum.id).id,
          ],
          reason: 'Todo',
          refundMethodId: other.id,
        ),
        failsFor(CashFailureReason.outdated),
      );

      // Sin decir cómo vuelve el dinero no se anula.
      await expectLater(
        ownerCash.voidSale(last.id, reason: 'Prueba automática'),
        failsFor(CashFailureReason.invalidPayment),
      );
      await ownerCash.voidSale(
        last.id,
        reason: 'Prueba automática: anulación',
        refundMethodId: other.id,
      );
      final voided = await cash.sale(last.id);
      expect(voided.voided, isTrue);
      expect(voided.paid, isFalse);
      expect(voided.charged, 0);
      expect((await cash.sessionSales(session.id)).first.voided, isTrue);
      // Anulada ya no se anula otra vez.
      await expectLater(
        ownerCash.voidSale(
          last.id,
          reason: 'Otra vez',
          refundMethodId: other.id,
        ),
        failsFor(CashFailureReason.outdated),
      );

      // Su boleta y la nota de crédito que la anula se anotan, para no dejarlas pendientes.
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final documents = (await cash.pendingDocuments())
          .where((document) => document.saleId == last.id)
          .toList();
      // La boleta, la nota de crédito de lo devuelto y la de la anulación.
      expect(documents.length, greaterThanOrEqualTo(2));
      for (final (index, document) in documents.indexed) {
        await cash.registerNumber(
          document.id,
          series: 'PR0$index',
          number: '$stamp',
        );
      }

      if (opened) {
        final session = (await cash.current())!;
        await cash.close(countedCash: session.expectedCash);
      }
    },
  );

  test(
    'el adelanto de una cita se cobra y, si se cancela, la dueña lo devuelve',
    () async {
      final client = ApiClient(baseUrl: sample['api'] as String);
      addTearDown(client.close);
      final access = AccessApiGateway(client);
      final employees = (await access.pinRoster(deviceToken: deviceToken))
          .employees;
      await access.loginWithPin(
        deviceToken: deviceToken,
        employeeId: employees
            .firstWhere((e) => e.fullName == 'Rosa Mendoza')
            .id,
        pin: pins['Rosa Mendoza'] as String,
      );
      final branches = BranchDirectory(client);
      final cash = CashApiGateway(client, branches);
      final agenda = AgendaApiGateway(client, branches);
      final booking = BookingApiGateway(client, branches);
      final clients = ClientsApiGateway(client, branches);
      final opened = await cash.current() == null;
      if (opened) {
        await cash.open(100);
      }

      // La radiofrecuencia pide S/ 50 de adelanto: la cita queda a la espera de él.
      final clientId = (await clients.duplicates('+51900000099')).single.id;
      final note = 'Prueba automática del adelanto · ${DateTime.now()}';
      final (:day, professional: _) = await bookService(
        booking,
        agenda,
        serviceName: 'Radiofrecuencia facial',
        clientId: clientId,
        note: note,
      );
      final appointment = (await agenda.loadDay(day)).appointments
          .singleWhere((appointment) => appointment.notes == note);
      expect(appointment.awaitsDeposit, isTrue);
      expect(appointment.deposit, 50);
      expect(appointment.canCharge, isFalse);

      // Su cobro es una venta de una sola línea, por el adelanto y nada más.
      final sale = await cash.depositSaleOf(appointment.id);
      expect(sale.paid, isFalse);
      expect(sale.total, 50);
      expect(sale.balanceDue, 50);
      expect(sale.lines.single.appointmentLineId, isNull);
      expect(sale.lines.single.productId, isNull);
      expect(sale.clientId, clientId);
      // Pedirla otra vez da la misma, no otra.
      expect((await cash.depositSaleOf(appointment.id)).id, sale.id);

      // Mientras no se cobra, la cita no tiene adelanto que resolver.
      expect(await cash.depositOf(appointment.id), isNull);

      // Se cobra con un método que no pasa por el cajón: la cita queda reservada, con el
      // adelanto pagado y a la espera.
      final methods = await cash.paymentMethods();
      final other = methods.firstWhere((method) => method.takesOperationNumber);
      final paid = await cash.pay(sale.id, [
        Payment(methodId: other.id, amount: 50),
      ]);
      expect(paid.paid, isTrue);
      expect(paid.deposit, isTrue);
      final booked = (await agenda.loadDay(day)).appointments
          .singleWhere((appointment) => appointment.notes == note);
      expect(booked.awaitsDeposit, isFalse);
      expect(booked.payment, PaymentStatus.depositPaid);
      final held = (await cash.depositOf(appointment.id))!;
      expect(held.state, DepositState.held);
      expect(held.amount, 50);

      // La clienta cancela a tiempo: el adelanto sigue ahí, a la espera de que se decida.
      await agenda.act(appointment.id, VisitAction.cancel);
      expect((await cash.depositOf(appointment.id))!.state, DepositState.held);
      // Y mientras nadie decida sigue a la vista en la Caja.
      final undecided = (await cash.undecidedDeposits()).singleWhere(
        (deposit) => deposit.appointmentId == appointment.id,
      );
      expect(undecided.amount, 50);
      expect(undecided.clientName, isNotEmpty);

      // Devolverlo en dinero no es cosa de recepción; la dueña sí, y ya decidido no se
      // decide otra vez.
      await expectLater(
        cash.resolveDeposit(held.id, refundMethodId: other.id),
        throwsA(isA<CashFailure>()),
      );
      final ownerClient = ApiClient(baseUrl: sample['api'] as String);
      addTearDown(ownerClient.close);
      await AccessApiGateway(ownerClient).loginWithPin(
        deviceToken: deviceToken,
        employeeId: employees
            .firstWhere((e) => e.fullName == 'Valeria Quispe')
            .id,
        pin: pins['Valeria Quispe'] as String,
      );
      final ownerCash = CashApiGateway(
        ownerClient,
        BranchDirectory(ownerClient),
      );
      final refunded = await ownerCash.resolveDeposit(
        held.id,
        refundMethodId: other.id,
      );
      expect(refunded.state, DepositState.refunded);
      expect(
        (await cash.depositOf(appointment.id))!.state,
        DepositState.refunded,
      );
      // Decidido, ya no está entre los que hay por decidir.
      expect(
        (await cash.undecidedDeposits()).map(
          (deposit) => deposit.appointmentId,
        ),
        isNot(contains(appointment.id)),
      );
      await expectLater(
        cash.resolveDeposit(held.id, toCredit: true),
        throwsA(
          isA<CashFailure>().having(
            (failure) => failure.reason,
            'motivo',
            CashFailureReason.outdated,
          ),
        ),
      );

      // Sus comprobantes se anotan, para no dejarlos pendientes.
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final documents = (await cash.pendingDocuments())
          .where((document) => document.saleId == sale.id)
          .toList();
      for (final (index, document) in documents.indexed) {
        await cash.registerNumber(
          document.id,
          series: 'AD0$index',
          number: '$stamp',
        );
      }

      if (opened) {
        final session = (await cash.current())!;
        await cash.close(countedCash: session.expectedCash);
      }
    },
  );
}
