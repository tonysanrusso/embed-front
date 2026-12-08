import 'package:embed_staff/features/cash/domain/model/product.dart';
import 'package:embed_staff/features/cash/presentation/deposit_outcome_flow.dart';
import 'package:embed_staff/features/cash/domain/model/appointment_ending.dart';
import 'package:embed_staff/features/cash/domain/model/undecided_deposit.dart';
import 'package:embed_staff/features/cash/domain/model/deposit.dart';
import 'package:embed_staff/core/links/link_opener.dart';
import 'package:embed_staff/core/printing/ticket_printing.dart';
import 'package:embed_staff/core/ui/pdf/pdf_view.dart';
import 'package:embed_staff/features/cash/domain/model/ticket_printer.dart';
import 'package:embed_staff/features/cash/application/cash_ports.dart';
import 'package:embed_staff/features/cash/domain/model/cash_failure.dart';
import 'package:embed_staff/features/cash/domain/model/sale_content.dart';
import 'package:embed_staff/features/cash/domain/model/sale_origin.dart';
import 'package:embed_staff/features/cash/presentation/cash_screen.dart';
import 'package:embed_staff/core/ui/amount_text.dart';
import 'package:embed_staff/features/cash/presentation/widgets/sale_flow.dart';
import 'package:embed_staff/features/cash/presentation/widgets/cash_history_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import '../../support/fake_ticket_printing.dart';
import 'support/cash_fakes.dart';

/// La caja: abrirla, cobrar una cita, anotar efectivo y cerrarla, con un servidor de
/// mentira.
void main() {
  setUpAll(loadAppFonts);

  group('un importe escrito', () {
    test('vale con punto o con coma, y hasta con céntimos', () {
      expect(parseAmount('100'), 100);
      expect(parseAmount(' 80,5 '), 80.5);
      expect(parseAmount('0.05'), 0.05);
    });

    test('un número se lee sin decimales de sobra y con coma', () {
      expect(numberText(10), '10');
      expect(numberText(12.5), '12,5');
    });

    test('no vale vacío, negativo, con letras ni con milésimas', () {
      for (final text in ['', '-5', '12a', '1.234', '1,2,3', '.']) {
        expect(parseAmount(text), isNull, reason: text);
      }
    });
  });

  group('la pantalla', () {
    late FakeCashGateway gateway;
    late int paid;

    // Los enlaces que se han pedido abrir, y si el dispositivo los abre.
    final opened = <Uri>[];
    var opens = true;

    // Con qué imprime el dispositivo: como una tablet, salvo que la prueba ponga otro.
    late FakeTicketPrinting printing;

    Future<void> pumpCash(
      WidgetTester tester, {
      bool open = true,
      bool canVoid = true,
      bool computer = false,
      void Function(FakeCashGateway gateway)? setup,
    }) async {
      useTabletScreen(tester);
      gateway = FakeCashGateway(open: open);
      setup?.call(gateway);
      paid = 0;
      opened.clear();
      opens = true;
      printing = FakeTicketPrinting(needsHost: !computer);
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [
            cashGatewayProvider.overrideWithValue(gateway),
            ticketPrintingProvider.overrideWithValue(printing),
            linkOpenerProvider.overrideWithValue((link) async {
              opened.add(link);
              return opens;
            }),
            // El visor de PDF de verdad es un complemento nativo.
            pdfViewProvider.overrideWithValue(
              (bytes) => Text('PDF de ${bytes.length} bytes'),
            ),
          ],
          child: inApp(
            Scaffold(
              body: CashScreen(
                active: true,
                walkInLabel: 'Clienta de paso',
                onPaid: () => paid++,
                canVoid: canVoid,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.widgetWithText(TextField, label);

    bool enabled(WidgetTester tester, String label) =>
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, label))
            .onPressed !=
        null;

    testWidgets('cerrada, se abre con el efectivo de fondo', (tester) async {
      await pumpCash(tester, open: false);

      expect(find.text('La caja está cerrada.'), findsOneWidget);
      expect(find.text('POR COBRAR'), findsNothing);
      // Sin el importe no se abre.
      expect(enabled(tester, 'Abrir la caja'), isFalse);

      await tester.enterText(field('Efectivo de fondo'), '150,50');
      await tester.pump();
      await tester.tap(find.text('Abrir la caja'));
      await tester.pumpAndSettle();

      expect(gateway.float, 150.5);
      expect(find.text('Abierta'), findsOneWidget);
      expect(find.text('desde las 08:55'), findsOneWidget);
      expect(find.text('POR COBRAR'), findsOneWidget);
      expect(find.textContaining('150.50'), findsNWidgets(2));
    });

    testWidgets('abierta, enseña lo que hay por cobrar y cómo va cada cita', (
      tester,
    ) async {
      await pumpCash(tester);

      expect(find.text('Camila Paredes Ríos'), findsOneWidget);
      expect(find.text('Finalizada'), findsOneWidget);
      expect(find.textContaining('80.00'), findsWidgets);
      // Elena ya pagó de adelanto todo lo que debe, y aún no ha terminado.
      expect(find.text('En curso'), findsOneWidget);
      expect(find.textContaining('adelanto de'), findsOneWidget);
      expect(find.text('Cobrar'), findsNWidgets(2));
    });

    testWidgets(
      'el adelanto de una cita cancelada que nadie decidió sigue a la vista, y se decide ahí',
      (tester) async {
        await pumpCash(
          tester,
          setup: (gateway) {
            gateway.deposits['cita-cancelada'] = const Deposit(
              id: 'adelanto-cancelada',
              amount: 30,
              currency: 'PEN',
              state: DepositState.held,
            );
            gateway.undecided = [
              UndecidedDeposit(
                appointmentId: 'cita-cancelada',
                clientName: 'Nadia Flores Ruiz',
                appointmentAt: DateTime(2026, 11, 16, 10),
                ending: AppointmentEnding.cancelledByCenter,
                amount: 30,
                currency: 'PEN',
              ),
            ];
          },
        );

        expect(find.text('ADELANTOS POR DECIDIR'), findsOneWidget);
        expect(find.text('Nadia Flores Ruiz'), findsOneWidget);
        expect(find.text('Por decidir'), findsOneWidget);
        expect(
          find.text(
            'Cita del lun, 16 nov, que no se hizo · adelanto de S/\u00A030.00',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Decidir'));
        await tester.pumpAndSettle();
        expect(find.byType(DepositOutcomeFlow), findsOneWidget);
        await tester.tap(find.text('Dejarlo como saldo a favor'));
        await tester.pumpAndSettle();
        expect(gateway.resolutions.single.depositId, 'adelanto-cancelada');
        expect(gateway.resolutions.single.toCredit, isTrue);

        // Decidido, deja de estar por decidir.
        await tester.tap(find.text('Listo'));
        await tester.pumpAndSettle();
        expect(find.text('ADELANTOS POR DECIDIR'), findsNothing);
      },
    );

    testWidgets('lo que quedó sin cobrar de otro día dice de qué día es', (
      tester,
    ) async {
      await pumpCash(tester);
      gateway.leftFromYesterday = true;
      await tester.runAsync(
        () async =>
            ProviderScope.containerOf(tester.element(find.byType(CashScreen)))
                .invalidate(pendingChargesProvider),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fiorella Chávez Mora'), findsOneWidget);
      // Solo ella dice el día: las de hoy no lo repiten.
      expect(find.text('mar, 17 nov'), findsOneWidget);
      expect(find.text('Finalizada'), findsNWidgets(2));
    });

    testWidgets('en efectivo se apunta lo que entrega y se da el vuelto', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      expect(find.text('Depilación láser axilas'), findsOneWidget);
      expect(find.text('A cobrar'), findsOneWidget);
      // Sin escribir nada es que entrega justo; si escribe menos de lo que debe, no se cobra.
      expect(enabled(tester, 'Cobrar S/ 80.00'), isTrue);
      await tester.enterText(field('Entrega en efectivo'), '50');
      await tester.pump();
      expect(find.text('No alcanza para lo que se debe.'), findsOneWidget);
      expect(enabled(tester, 'Cobrar S/ 80.00'), isFalse);

      await tester.enterText(field('Entrega en efectivo'), '100');
      await tester.pump();
      expect(find.text('S/ 20.00'), findsOneWidget);
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      final payment = gateway.payments.single;
      expect(payment.saleId, 'venta-cita-camila');
      expect(payment.payments.single.methodId, FakeCashGateway.cashId);
      expect(payment.payments.single.amount, 80);
      expect(payment.payments.single.cashReceived, 100);
      // Cobrado, se queda a la vista con el vuelto hasta pulsar «Listo».
      expect(paid, 0);
      expect(find.text('Cobrado.'), findsOneWidget);
      expect(find.text('Vuelto'), findsOneWidget);
      expect(find.text('S/ 20.00'), findsOneWidget);
      expect(field('Entrega en efectivo'), findsNothing);
      expect(find.text('A cobrar'), findsNothing);
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(paid, 1);
      // De vuelta en la caja: ya no está por cobrar y el efectivo ha subido.
      expect(find.text('Camila Paredes Ríos'), findsNothing);
      expect(find.text('S/ 280.00'), findsOneWidget);
    });

    testWidgets('con otro método no hay nada más que escribir', (tester) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      // «Yape» está también en el resumen de la caja, debajo: aquí, el del cobro.
      await tester.tap(
        find.descendant(of: find.byType(SaleFlow), matching: find.text('Yape')),
      );
      await tester.pump();
      expect(field('Entrega en efectivo'), findsNothing);
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      final payment = gateway.payments.single.payments.single;
      expect(payment.methodId, FakeCashGateway.yapeId);
      expect(payment.cashReceived, isNull);
      expect(find.text('Cobrado.'), findsOneWidget);
    });

    testWidgets('si entrega justo no hace falta escribir nada', (tester) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      final payment = gateway.payments.single.payments.single;
      expect(payment.amount, 80);
      expect(payment.cashReceived, isNull);
      expect(find.text('Cobrado.'), findsOneWidget);
    });

    testWidgets(
      'con varios métodos se escribe lo de cada uno y el último se lleva el resto',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();
        Finder inSale(String label) => find.descendant(
          of: find.byType(SaleFlow),
          matching: find.text(label),
        );

        await tester.tap(find.text('Pagar con varios métodos'));
        await tester.pump();
        // Sigue marcado el efectivo; falta marcar con qué más paga.
        expect(find.textContaining('Marca los métodos'), findsOneWidget);
        await tester.tap(inSale('Yape'));
        await tester.pump();

        // Sin el importe del primero no se cobra, ni si se pasa de lo que se debe.
        expect(enabled(tester, 'Cobrar S/ 80.00'), isFalse);
        await tester.enterText(field('Importe'), '90');
        await tester.pump();
        expect(
          find.text('Los importes pasan de lo que se debe.'),
          findsOneWidget,
        );
        expect(enabled(tester, 'Cobrar S/ 80.00'), isFalse);

        await tester.enterText(field('Importe'), '50,50');
        await tester.pump();
        expect(find.text('el resto'), findsOneWidget);
        expect(find.text('S/ 29.50'), findsOneWidget);
        await tester.tap(find.text('Cobrar S/ 80.00'));
        await tester.pumpAndSettle();

        final payments = gateway.payments.single.payments;
        expect(payments.map((payment) => payment.methodId), [
          FakeCashGateway.cashId,
          FakeCashGateway.yapeId,
        ]);
        expect(payments.map((payment) => payment.amount), [50.5, 29.5]);
        // Con varios, lo de efectivo es justo lo que entrega: no hay vuelto.
        expect(payments.first.cashReceived, isNull);
        expect(find.text('Cobrado.'), findsOneWidget);
      },
    );

    testWidgets(
      'de varios métodos se vuelve a uno solo sin perder el primero',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Pagar con varios métodos'));
        await tester.pump();
        await tester.tap(
          find.descendant(
            of: find.byType(SaleFlow),
            matching: find.text('Yape'),
          ),
        );
        await tester.pump();
        expect(field('Importe'), findsOneWidget);

        await tester.tap(find.text('Pagar con uno solo'));
        await tester.pump();
        expect(field('Importe'), findsNothing);
        expect(field('Entrega en efectivo'), findsOneWidget);
      },
    );

    testWidgets('el saldo a favor de la clienta se usa y se deja de usar', (
      tester,
    ) async {
      await pumpCash(tester);
      gateway.credit = 30;
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      expect(find.text('Tiene S/ 30.00 de saldo a favor'), findsOneWidget);
      await tester.tap(find.text('Usarlo todo'));
      await tester.pumpAndSettle();

      expect(gateway.contents['venta-cita-camila']!.credit, 30);
      expect(find.text('Usando S/ 30.00 de su saldo a favor'), findsOneWidget);
      expect(find.text('− S/ 30.00'), findsOneWidget);
      expect(enabled(tester, 'Cobrar S/ 50.00'), isTrue);

      await tester.tap(find.text('No usarlo'));
      await tester.pumpAndSettle();
      expect(gateway.contents['venta-cita-camila']!.credit, 0);
      expect(enabled(tester, 'Cobrar S/ 80.00'), isTrue);
    });

    testWidgets('del saldo a favor se puede usar solo una parte, y cambiarla', (
      tester,
    ) async {
      await pumpCash(tester);
      gateway.credit = 200;
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Usar una parte'));
      await tester.pump();
      // Tiene más de lo que cabe: se dice hasta cuánto.
      expect(
        find.text(
          'Tiene S/ 200.00 de saldo a favor. En esta venta caben hasta S/ 80.00.',
        ),
        findsOneWidget,
      );
      // Sin importe, con cero o con más de lo que cabe no se puede usar.
      expect(enabled(tester, 'Usar'), isFalse);
      await tester.enterText(field('Cuánto se usa'), '120');
      await tester.pump();
      expect(find.text('No puede pasar de S/ 80.00.'), findsOneWidget);
      expect(enabled(tester, 'Usar'), isFalse);

      await tester.enterText(field('Cuánto se usa'), '35,50');
      await tester.pump();
      await tester.tap(find.text('Usar S/ 35.50'));
      await tester.pumpAndSettle();
      expect(gateway.contents['venta-cita-camila']!.credit, 35.5);
      expect(find.text('Usando S/ 35.50 de su saldo a favor'), findsOneWidget);
      expect(enabled(tester, 'Cobrar S/ 44.50'), isTrue);

      // Se cambia partiendo de lo que ya se usa; cancelar lo deja como estaba.
      await tester.tap(find.text('Cambiar'));
      await tester.pump();
      expect(find.text('35,5'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      expect(gateway.contents['venta-cita-camila']!.credit, 35.5);
      await tester.tap(find.text('Cambiar'));
      await tester.pump();
      await tester.enterText(field('Cuánto se usa'), '80');
      await tester.pump();
      await tester.tap(find.text('Usar S/ 80.00'));
      await tester.pumpAndSettle();
      expect(gateway.contents['venta-cita-camila']!.credit, 80);
    });

    testWidgets(
      'si tiene más saldo del que debe, usa solo lo que debe y no paga nada',
      (tester) async {
        await pumpCash(tester);
        gateway.credit = 200;
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();

        expect(find.text('Tiene S/ 200.00 de saldo a favor'), findsOneWidget);
        await tester.tap(find.text('Usarlo todo'));
        await tester.pumpAndSettle();

        expect(gateway.contents['venta-cita-camila']!.credit, 80);
        expect(find.textContaining('no hay nada que cobrar'), findsOneWidget);
        await tester.tap(find.text('Dar por cobrada'));
        await tester.pumpAndSettle();
        expect(gateway.payments.single.payments, isEmpty);
      },
    );

    /// Lleva a la vista lo que se va a tocar, y lo toca.
    /// Lo que se ve en la venta, no en la caja que queda detrás.
    Finder inSale(Finder finder) =>
        find.descendant(of: find.byType(SaleFlow), matching: finder);

    Future<void> reach(WidgetTester tester, Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
    }

    testWidgets('al cobro se le añade un servicio que se hizo sin reservar', (
      tester,
    ) async {
      await pumpCash(tester);
      await reach(tester, find.text('Cobrar').first);
      await tester.pumpAndSettle();
      // La venta de una cita es de su clienta: no hay a quién ponérsela.
      expect(find.text('Esta venta no es de ninguna ficha.'), findsNothing);

      await reach(tester, find.text('Añadir un servicio que se le hizo'));
      await tester.pumpAndSettle();
      expect(find.text('S/ 40.00'), findsOneWidget);
      // Uno sin variantes: basta con decir quién lo hizo.
      await reach(tester, find.text('Diseño de cejas'));
      await tester.pumpAndSettle();
      expect(find.text('¿Cuál?'), findsNothing);
      await reach(tester, find.text('Marta Díaz'));
      await tester.pumpAndSettle();
      expect(gateway.extras['venta-cita-camila'], [
        (serviceId: 'cejas', variantId: null, professionalId: 'marta'),
      ]);
      // Entra en la venta, y el panel se recoge.
      expect(find.text('Cejas con hilo'), findsOneWidget);
      expect(find.text('Cobrar S/ 120.00'), findsOneWidget);
      expect(find.text('¿Quién lo hizo?'), findsNothing);

      // Con variantes hay que decir cuál antes de decir quién.
      await reach(tester, find.text('Añadir un servicio que se le hizo'));
      await tester.pumpAndSettle();
      await reach(tester, find.text('Depilación láser'));
      await tester.pumpAndSettle();
      await reach(tester, find.text('Carla Rojas'));
      await tester.pumpAndSettle();
      expect(gateway.extras['venta-cita-camila'], hasLength(1));
      await reach(tester, find.text('Piernas'));
      await tester.pumpAndSettle();
      await reach(tester, find.text('Carla Rojas'));
      await tester.pumpAndSettle();
      expect(gateway.extras['venta-cita-camila']!.last, (
        serviceId: 'laser',
        variantId: 'piernas',
        professionalId: 'carla',
      ));
    });

    testWidgets('si el servicio no se puede añadir, se dice por qué', (
      tester,
    ) async {
      await pumpCash(tester);
      await reach(tester, find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await reach(tester, find.text('Añadir un servicio que se le hizo'));
      await tester.pumpAndSettle();
      await reach(tester, find.text('Diseño de cejas'));
      await tester.pumpAndSettle();
      gateway.failure = const CashFailure(CashFailureReason.unexpected);
      await reach(tester, find.text('Marta Díaz'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No se ha podido añadir el servicio.'),
        findsOneWidget,
      );
      expect(gateway.extras, isEmpty);
    });

    testWidgets(
      'una venta rápida se pone a nombre de alguien, se cambia y se deja de paso',
      (tester) async {
        await pumpCash(tester);
        await reach(tester, find.text('Venta rápida'));
        await tester.pumpAndSettle();
        // Una venta rápida no lleva servicios: no hay extra que añadir.
        expect(find.text('Añadir un servicio que se le hizo'), findsNothing);
        // De quién es va arriba, y empieza de paso.
        expect(find.text('CLIENTA'), findsOneWidget);
        expect(find.text('De paso'), findsOneWidget);
        expect(find.text('Quitar'), findsNothing);

        Future<void> pick(String search, String name) async {
          await tester.enterText(
            find.widgetWithText(TextField, 'Nombre, teléfono o documento'),
            search,
          );
          await tester.pumpAndSettle();
          await reach(tester, find.text(name).last);
          await tester.pumpAndSettle();
        }

        await reach(tester, find.text('Elegir clienta'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre, teléfono o documento'),
          'zz',
        );
        await tester.pumpAndSettle();
        expect(find.text('Nadie con esos datos.'), findsOneWidget);
        await pick('cami', 'Camila Paredes Ríos');
        expect(gateway.assigned, {'venta-rapida-1': 'camila'});
        expect(inSale(find.text('Camila Paredes Ríos')), findsOneWidget);
        expect(find.text('De paso'), findsNothing);

        // Era otra persona: se cambia.
        await reach(tester, find.text('Cambiar'));
        await tester.pumpAndSettle();
        await pick('luc', 'Lucía Romero');
        expect(gateway.assigned, {'venta-rapida-1': 'lucia'});
        expect(inSale(find.text('Lucía Romero')), findsOneWidget);

        // Y si no era de nadie, se quita.
        await reach(tester, find.text('Quitar'));
        await tester.pumpAndSettle();
        expect(gateway.assigned, {'venta-rapida-1': null});
        expect(find.text('De paso'), findsOneWidget);
      },
    );

    testWidgets('cobrada a nombre de alguien, ya no se cambia de clienta', (
      tester,
    ) async {
      await pumpCash(tester);
      await reach(tester, find.text('Venta rápida'));
      await tester.pumpAndSettle();
      await reach(tester, find.text('Elegir clienta'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre, teléfono o documento'),
        'cami',
      );
      await tester.pumpAndSettle();
      await reach(tester, find.text('Camila Paredes Ríos').last);
      await tester.pumpAndSettle();
      await reach(tester, find.text('Sérum'));
      await tester.pumpAndSettle();
      await reach(tester, find.text('Cobrar S/ 140.00'));
      await tester.pumpAndSettle();

      expect(inSale(find.text('Camila Paredes Ríos')), findsOneWidget);
      expect(find.text('Cambiar'), findsNothing);
      expect(find.text('Quitar'), findsNothing);
    });

    testWidgets('con pocos productos no hay nada que buscar', (tester) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Añadir producto'));
      await tester.pump();
      expect(find.text('Sérum'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Buscar producto'), findsNothing);
    });

    testWidgets('con muchos productos se busca entre ellos', (tester) async {
      await pumpCash(
        tester,
        setup: (gateway) => gateway.moreProducts = [
          for (var number = 1; number <= 8; number++)
            Product(id: 'crema-$number', name: 'Crema nº $number', price: 50),
        ],
      );
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Añadir producto'));
      await tester.pump();

      await tester.enterText(
        find.widgetWithText(TextField, 'Buscar producto'),
        'serum',
      );
      await tester.pump();
      expect(find.text('Sérum'), findsOneWidget);
      expect(find.text('Crema nº 1'), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextField, 'Buscar producto'),
        'champú',
      );
      await tester.pump();
      expect(find.text('Ningún producto se llama así.'), findsOneWidget);
    });

    testWidgets('una venta rápida nace vacía y se le añaden productos', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Venta rápida'));
      await tester.pumpAndSettle();

      // Vacía no se cobra: ni por error.
      expect(find.text('Aún no lleva nada.'), findsOneWidget);
      expect(find.text('Añadir descuento'), findsNothing);
      expect(find.text('COMPROBANTE'), findsNothing);
      expect(
        find.text('Añade lo que se lleva para poder cobrar.'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(SaleFlow),
          matching: find.byType(FilledButton),
        ),
        findsNothing,
      );

      // No hay otra cosa que hacer en ella: la lista de productos ya está abierta.
      expect(find.text('PRODUCTOS'), findsOneWidget);
      expect(find.text('Añadir producto'), findsNothing);
      await tester.tap(find.text('Sérum'));
      await tester.pumpAndSettle();
      expect(enabled(tester, 'Cobrar S/ 140.00'), isTrue);

      // En una venta rápida no se sabe quién lo vendió: se pregunta, sin obligar.
      await tester.tap(find.text('¿Quién lo vendió?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marta Díaz'));
      await tester.pumpAndSettle();
      expect(
        gateway.contents['venta-rapida-1']!.products.single.professionalId,
        'marta',
      );
      expect(find.text('Lo vendió Marta Díaz'), findsOneWidget);

      // Tocarlo otra vez suma uno, igual que el «+» de su línea.
      await tester.tap(find.text('Sérum').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Uno más'));
      await tester.pumpAndSettle();
      expect(gateway.contents['venta-rapida-1']!.products.single.quantity, 3);
      await tester.tap(find.text('Protector solar'));
      await tester.pumpAndSettle();
      expect(enabled(tester, 'Cobrar S/ 505.00'), isTrue);

      // Con «−» baja; a cero, el producto se va.
      await tester.tap(find.byTooltip('Uno menos').last);
      await tester.pumpAndSettle();
      expect(
        gateway.contents['venta-rapida-1']!.products.map((p) => p.productId),
        ['serum'],
      );
      await tester.tap(find.text('Cerrar'));
      await tester.pump();
      expect(find.text('PRODUCTOS'), findsNothing);

      await tester.tap(find.text('Cobrar S/ 420.00'));
      await tester.pumpAndSettle();
      expect(gateway.payments.single.saleId, 'venta-rapida-1');
      expect(gateway.payments.single.payments.single.amount, 420);
      expect(find.text('Cobrado.'), findsOneWidget);
      // Salir de una venta ya cobrada, aunque sea con la flecha, no la descarta.
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(gateway.discarded, isEmpty);
      expect(paid, 1);
      expect(find.text('POR COBRAR'), findsOneWidget);
    });

    testWidgets(
      'sin productos en el catálogo no se abre una venta rápida, y se dice dónde darlos de alta',
      (tester) async {
        await pumpCash(tester, setup: (gateway) => gateway.noProducts = true);

        expect(enabled(tester, 'Venta rápida'), isFalse);
        expect(
          find.text(
            'Para vender productos sin cita, dalos de alta en Ajustes → Catálogo → Productos.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('con productos no sale el aviso de darlos de alta', (
      tester,
    ) async {
      await pumpCash(tester);

      expect(enabled(tester, 'Venta rápida'), isTrue);
      expect(find.textContaining('dalos de alta'), findsNothing);
    });

    testWidgets('salir de una venta rápida sin cobrar la descarta', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Venta rápida'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(gateway.discarded, ['venta-rapida-1']);
      expect(find.text('POR COBRAR'), findsOneWidget);
    });

    testWidgets('salir del cobro de una cita no descarta nada', (tester) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(gateway.discarded, isEmpty);
      expect(find.text('Camila Paredes Ríos'), findsOneWidget);
    });

    testWidgets('con la caja cerrada desde otra tablet no se abre la venta', (
      tester,
    ) async {
      await pumpCash(tester);
      gateway.failure = const CashFailure(CashFailureReason.closed);

      await tester.tap(find.text('Venta rápida'));
      await tester.pumpAndSettle();

      expect(
        find.text('La caja está cerrada. Hay que abrirla para seguir.'),
        findsOneWidget,
      );
      expect(find.byType(SaleFlow), findsNothing);
    });

    testWidgets('al cobrar una cita se añade lo que se lleve además', (
      tester,
    ) async {
      await pumpCash(tester);
      gateway.credit = 30;
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usarlo todo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir producto'));
      await tester.pump();
      await tester.tap(find.text('Sérum'));
      await tester.pumpAndSettle();

      // El servicio sigue ahí, y el saldo a favor se suelta: cuánto cabe ha cambiado.
      final content = gateway.contents['venta-cita-camila']!;
      expect(content.products.single.productId, 'serum');
      expect(content.credit, 0);
      expect(find.text('Depilación láser axilas'), findsOneWidget);
      expect(enabled(tester, 'Cobrar S/ 220.00'), isTrue);

      await tester.tap(find.byTooltip('Uno menos'));
      await tester.pumpAndSettle();
      expect(gateway.contents['venta-cita-camila']!.products, isEmpty);
      expect(enabled(tester, 'Cobrar S/ 80.00'), isTrue);
    });

    testWidgets('el adelanto de una cita se cobra tal cual, sin más opciones', (
      tester,
    ) async {
      useTabletScreen(tester);
      gateway = FakeCashGateway()..credit = 40;
      var closed = 0;
      var done = 0;
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [cashGatewayProvider.overrideWithValue(gateway)],
          child: inApp(
            Scaffold(
              body: SaleFlow(
                origin: const SaleOrigin.deposit('cita-ana'),
                about: 'Ana Torres',
                onClose: () => closed++,
                onPaid: () => done++,
                canVoid: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Adelanto de la cita'), findsOneWidget);
      // Un adelanto no lleva productos, descuento ni saldo a favor, aunque lo tenga.
      expect(find.text('Añadir producto'), findsNothing);
      expect(find.text('Añadir descuento'), findsNothing);
      expect(find.textContaining('saldo a favor'), findsNothing);
      // Sí lleva su comprobante.
      expect(find.text('COMPROBANTE'), findsOneWidget);

      await tester.tap(find.text('Cobrar S/ 30.00'));
      await tester.pumpAndSettle();

      expect(gateway.payments.single.saleId, 'adelanto-cita-ana');
      expect(gateway.payments.single.payments.single.amount, 30);
      expect(gateway.payments.single.document!.typeCode, 'BOLETA');
      // Cobrado, se queda a la vista hasta pulsar «Listo». Un adelanto no se anula.
      expect(find.text('Cobrado.'), findsOneWidget);
      expect(find.text('Anular la venta'), findsNothing);
      expect(done, 0);
      await tester.tap(find.text('Listo'));
      expect(done, 1);
      expect(closed, 0);
    });

    testWidgets(
      'cobrada, el ticket se pasa por WhatsApp al teléfono de su ficha',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cobrar S/ 80.00'));
        await tester.pumpAndSettle();

        // Tiene ficha: no se le pide el número.
        expect(find.text('WhatsApp, con el prefijo (+51…)'), findsNothing);
        await tester.tap(find.text('Pasar el ticket por WhatsApp'));
        await tester.pumpAndSettle();

        expect(gateway.whatsappsAsked.single, (
          saleId: 'venta-cita-camila',
          phone: null,
        ));
        expect(opened.single.host, 'wa.me');
        expect(find.textContaining('WhatsApp se ha abierto'), findsOneWidget);

        // Si el dispositivo no lo abre, se dice.
        opens = false;
        await tester.tap(find.text('Pasar el ticket por WhatsApp'));
        await tester.pumpAndSettle();
        expect(
          find.text('No se ha podido abrir WhatsApp en este dispositivo.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('cobrada, el ticket se ve y se envía por email', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ver el ticket'));
      await tester.pumpAndSettle();
      expect(find.text('Ticket'), findsOneWidget);
      expect(find.text('PDF de 4 bytes'), findsOneWidget);
      expect(gateway.ticketsAsked, ['venta-cita-camila']);
      await tester.tap(find.byTooltip('Volver al cobro'));
      await tester.pumpAndSettle();
      expect(find.text('PDF de 4 bytes'), findsNothing);

      // El email de su ficha llega escrito.
      expect(find.text('camila@correo.pe'), findsOneWidget);
      await tester.tap(find.text('Enviar el ticket'));
      await tester.pumpAndSettle();
      expect(gateway.ticketsSent.single, (
        saleId: 'venta-cita-camila',
        email: 'camila@correo.pe',
      ));
      expect(find.text('Enviado a camila@correo.pe.'), findsOneWidget);

      // Se puede enviar a otro; si el correo no sale, se dice y se puede reintentar.
      gateway.mailWorks = false;
      await tester.enterText(
        field('Email para enviar el ticket'),
        ' otra@correo.pe ',
      );
      await tester.pump();
      expect(find.textContaining('Enviado a'), findsNothing);
      await tester.tap(find.text('Enviar el ticket'));
      await tester.pumpAndSettle();
      expect(gateway.ticketsSent.last.email, 'otra@correo.pe');
      expect(
        find.text(
          'El correo a otra@correo.pe no ha salido. Puedes reintentarlo.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('sin impresora de tickets, imprimir no se ofrece', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      expect(find.text('Ver el ticket'), findsOneWidget);
      expect(find.text('Imprimir el ticket'), findsNothing);
      expect(printing.printed, isEmpty);
    });

    testWidgets(
      'con impresora, el ticket se imprime al pedirlo, en una tira de su rollo',
      (tester) async {
        await pumpCash(
          tester,
          setup: (gateway) => gateway.printer = const TicketPrinter(
            roll: TicketRoll.mm80,
            host: '192.168.1.50',
            printOnCharge: false,
          ),
        );
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cobrar S/ 80.00'));
        await tester.pumpAndSettle();

        // Al cobrar no sale solo: el centro no lo ha puesto así.
        expect(printing.printed, isEmpty);
        await tester.tap(find.text('Imprimir el ticket'));
        await tester.pumpAndSettle();
        expect(gateway.rollTicketsAsked.single, (
          saleId: 'venta-cita-camila',
          roll: TicketRoll.mm80,
        ));
        // A la impresora va la tira, no la hoja que se ve en pantalla.
        expect(printing.printed.single, (bytes: 6, host: '192.168.1.50'));
        expect(gateway.ticketsAsked, isEmpty);
        expect(find.textContaining('No se ha podido imprimir'), findsNothing);

        // Con la impresora apagada, lo dice y se puede reintentar.
        printing.off = true;
        await tester.tap(find.text('Imprimir el ticket'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'No se ha podido imprimir el ticket. Comprueba que la impresora '
            'está encendida y conectada, y vuelve a intentarlo.',
          ),
          findsOneWidget,
        );
        printing.off = false;
        await tester.tap(find.text('Imprimir el ticket'));
        await tester.pumpAndSettle();
        expect(find.textContaining('No se ha podido imprimir'), findsNothing);
        expect(printing.printed, hasLength(2));

        // Si lo que falla es pedir el ticket, se dice lo que ha pasado.
        gateway.failure = const CashFailure(CashFailureReason.unreachable);
        await tester.tap(find.text('Imprimir el ticket'));
        await tester.pumpAndSettle();
        expect(find.textContaining('conexión'), findsOneWidget);
        expect(printing.printed, hasLength(2));
      },
    );

    testWidgets(
      'si el centro lo ha puesto así, el ticket sale solo al cobrar',
      (tester) async {
        await pumpCash(
          tester,
          setup: (gateway) => gateway.printer = const TicketPrinter(
            roll: TicketRoll.mm58,
            host: '192.168.1.50',
            printOnCharge: true,
          ),
        );
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();
        expect(printing.printed, isEmpty);
        await tester.tap(find.text('Cobrar S/ 80.00'));
        await tester.pumpAndSettle();

        expect(find.text('Cobrado.'), findsOneWidget);
        expect(gateway.rollTicketsAsked.single, (
          saleId: 'venta-cita-camila',
          roll: TicketRoll.mm58,
        ));
        expect(printing.printed.single, (bytes: 6, host: '192.168.1.50'));
        // Se puede sacar otra copia.
        await tester.tap(find.text('Imprimir el ticket'));
        await tester.pumpAndSettle();
        expect(printing.printed, hasLength(2));

        // Al volver a la venta desde la lista no se imprime otra vez sola.
        await tester.tap(find.text('Listo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ventas de la caja'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        expect(find.text('Imprimir el ticket'), findsOneWidget);
        expect(printing.printed, hasLength(2));
      },
    );

    testWidgets(
      'si el ticket no sale solo al cobrar, la venta queda cobrada y lo dice',
      (tester) async {
        await pumpCash(
          tester,
          setup: (gateway) => gateway.printer = const TicketPrinter(
            roll: TicketRoll.mm80,
            host: '192.168.1.50',
            printOnCharge: true,
          ),
        );
        printing.off = true;
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cobrar S/ 80.00'));
        await tester.pumpAndSettle();

        expect(find.text('Cobrado.'), findsOneWidget);
        expect(gateway.paidSales, contains('venta-cita-camila'));
        expect(find.textContaining('No se ha podido imprimir'), findsOneWidget);
      },
    );

    // La del centro solo vale para un ordenador: no tiene dirección en la red.
    void installedOnly(FakeCashGateway gateway) =>
        gateway.printer = const TicketPrinter(
          roll: TicketRoll.mm80,
          host: null,
          printOnCharge: true,
        );

    testWidgets('una impresora sin dirección en la red no sirve a una tablet', (
      tester,
    ) async {
      await pumpCash(tester, setup: installedOnly);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      expect(find.text('Cobrado.'), findsOneWidget);
      expect(find.text('Imprimir el ticket'), findsNothing);
      expect(printing.printed, isEmpty);
      expect(gateway.rollTicketsAsked, isEmpty);
    });

    testWidgets(
      'un ordenador imprime sin dirección, con la que tiene instalada',
      (tester) async {
        await pumpCash(tester, computer: true, setup: installedOnly);
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cobrar S/ 80.00'));
        await tester.pumpAndSettle();

        expect(find.text('Imprimir el ticket'), findsOneWidget);
        expect(printing.printed.single, (bytes: 6, host: null));
      },
    );

    testWidgets('sin un email al que enviar el ticket, lo dice', (
      tester,
    ) async {
      await pumpCash(tester);
      // La cita de Elena: su ficha no tiene email.
      await tester.tap(find.text('Cobrar').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dar por cobrada'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Enviar el ticket'));
      await tester.pumpAndSettle();

      expect(
        find.text('Falta un email válido al que enviarlo.'),
        findsOneWidget,
      );
      expect(gateway.ticketsSent, isEmpty);
    });

    /// Cobra la cita de Camila en efectivo justo y vuelve a la caja.
    Future<void> chargeCamila(WidgetTester tester) async {
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
    }

    testWidgets('a una venta de la caja se vuelve para ver su ticket', (
      tester,
    ) async {
      await pumpCash(tester);
      await chargeCamila(tester);

      await tester.tap(find.text('Ventas de la caja'));
      await tester.pumpAndSettle();
      expect(find.text('1 VENTA'), findsOneWidget);
      expect(find.text('Camila Paredes Ríos'), findsOneWidget);
      // Se distingue de otra de la misma clienta: qué se vendió, de qué cita, su ticket,
      // cómo se pagó y quién la cobró.
      expect(
        find.text('Limpieza facial profunda · cita de las 09:00'),
        findsOneWidget,
      );
      expect(
        find.text('Ticket 0001 · Efectivo · cobró Rosa Mendoza'),
        findsOneWidget,
      );

      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();
      // Se ve como quedó: cobrada, con su ticket, y sin nada que cambiar.
      expect(find.text('Venta'), findsOneWidget);
      expect(find.text('Cobrado.'), findsOneWidget);
      expect(find.text('Añadir producto'), findsNothing);
      await tester.tap(find.text('Ver el ticket'));
      await tester.pumpAndSettle();
      expect(gateway.ticketsAsked, ['venta-cita-camila']);
      await tester.tap(find.byTooltip('Volver al cobro'));
      await tester.pumpAndSettle();

      // Al salir se vuelve a la lista, y nada se descarta.
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(find.text('1 VENTA'), findsOneWidget);
      expect(gateway.discarded, isEmpty);
    });

    testWidgets(
      'una administradora anula una venta, con su motivo y su devolución',
      (tester) async {
        await pumpCash(tester);
        await chargeCamila(tester);
        await tester.tap(find.text('Ventas de la caja'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();

        // La barra dice de quién es y su ticket.
        expect(find.textContaining('· Ticket 0001'), findsOneWidget);
        await tester.tap(find.text('Anular la venta'));
        await tester.pumpAndSettle();
        // Y antes de anular se repite cuál es.
        expect(
          find.textContaining(RegExp(r'^Ticket 0001 · .+ · S/')),
          findsOneWidget,
        );
        expect(find.text('CÓMO VUELVEN LOS S/ 80.00'), findsOneWidget);
        // Sin motivo y sin decir cómo vuelve el dinero no se anula.
        expect(enabled(tester, 'Anular la venta'), isFalse);
        await tester.enterText(
          field('Motivo'),
          ' Se cobró el servicio equivocado ',
        );
        await tester.pump();
        expect(enabled(tester, 'Anular la venta'), isFalse);
        await tester.tap(find.text('Saldo a favor'));
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Anular la venta'));
        await tester.pumpAndSettle();

        expect(gateway.voids.single, (
          saleId: 'venta-cita-camila',
          reason: 'Se cobró el servicio equivocado',
          methodId: null,
          toCredit: true,
        ));
        expect(find.text('Esta venta está anulada.'), findsOneWidget);
        expect(find.text('Anular la venta'), findsNothing);

        // En la lista sigue, pero anulada.
        await tester.tap(find.text('Listo'));
        await tester.pumpAndSettle();
        expect(find.text('Anulada'), findsOneWidget);
      },
    );

    testWidgets(
      'el ticket de una venta anulada se ve y se imprime: dice que está anulada',
      (tester) async {
        await pumpCash(
          tester,
          setup: (gateway) => gateway.printer = const TicketPrinter(
            roll: TicketRoll.mm80,
            host: '192.168.1.50',
            printOnCharge: false,
          ),
        );
        await chargeCamila(tester);
        await tester.tap(find.text('Ventas de la caja'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Anular la venta'));
        await tester.pumpAndSettle();
        await tester.enterText(field('Motivo'), 'Error al cobrar');
        await tester.tap(find.text('Saldo a favor'));
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Anular la venta'));
        await tester.pumpAndSettle();
        expect(find.text('Esta venta está anulada.'), findsOneWidget);

        await tester.tap(find.text('Imprimir el ticket'));
        await tester.pumpAndSettle();
        expect(gateway.rollTicketsAsked.single, (
          saleId: 'venta-cita-camila',
          roll: TicketRoll.mm80,
        ));
        expect(printing.printed.single, (bytes: 6, host: '192.168.1.50'));

        await tester.tap(find.text('Ver el ticket'));
        await tester.pumpAndSettle();
        expect(gateway.ticketsAsked, ['venta-cita-camila']);
      },
    );

    testWidgets(
      'el dinero de una venta anulada puede volver con un método de pago',
      (tester) async {
        await pumpCash(tester);
        await chargeCamila(tester);
        await tester.tap(find.text('Ventas de la caja'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Anular la venta'));
        await tester.pumpAndSettle();

        await tester.enterText(field('Motivo'), 'Error al cobrar');
        // Se puede arrepentir: «No anular» vuelve a la venta cobrada.
        await tester.tap(find.text('No anular'));
        await tester.pumpAndSettle();
        expect(find.text('Cobrado.'), findsOneWidget);
        expect(gateway.voids, isEmpty);

        await tester.tap(find.text('Anular la venta'));
        await tester.pumpAndSettle();
        await tester.enterText(field('Motivo'), 'Error al cobrar');
        await tester.tap(
          find.descendant(
            of: find.byType(SaleFlow),
            matching: find.text('Efectivo'),
          ),
        );
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Anular la venta'));
        await tester.pumpAndSettle();

        expect(gateway.voids.single.methodId, FakeCashGateway.cashId);
        expect(gateway.voids.single.toCredit, isFalse);
      },
    );

    testWidgets('recepción ve las ventas pero no las anula', (tester) async {
      await pumpCash(tester, canVoid: false);
      await chargeCamila(tester);
      await tester.tap(find.text('Ventas de la caja'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();

      expect(find.text('Ver el ticket'), findsOneWidget);
      expect(find.text('Anular la venta'), findsNothing);
    });

    testWidgets(
      'una venta de paso anulada no puede quedar como saldo a favor',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Venta rápida'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sérum'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cobrar S/ 140.00'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Anular la venta'));
        await tester.pumpAndSettle();
        expect(find.text('CÓMO VUELVEN LOS S/ 140.00'), findsOneWidget);
        expect(find.text('Saldo a favor'), findsNothing);
      },
    );

    testWidgets('una caja abierta desde otro día dice desde cuál', (
      tester,
    ) async {
      await pumpCash(tester);
      expect(find.text('desde las 08:55'), findsOneWidget);

      gateway.openedToday = false;
      await tester.runAsync(
        () async =>
            ProviderScope.containerOf(tester.element(find.byType(CashScreen)))
                .invalidate(cashSessionProvider),
      );
      await tester.pumpAndSettle();
      expect(find.text('desde el mié, 18 nov a las 08:55'), findsOneWidget);
    });

    testWidgets('las cajas anteriores dicen cómo cuadró cada una', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cajas anteriores'));
      await tester.pumpAndSettle();

      expect(find.text('ÚLTIMOS 30 DÍAS'), findsOneWidget);
      // La de hoy sigue abierta; a la de ayer le faltó dinero y la anterior cuadró.
      // Debajo sigue la caja, que también dice que está abierta: se mira solo la lista.
      expect(
        find.descendant(
          of: find.byType(CashHistoryView),
          matching: find.text('Abierta'),
        ),
        findsOneWidget,
      );
      expect(find.text('Faltaron S/ 10.00'), findsOneWidget);
      expect(find.text('Cuadró'), findsOneWidget);
      // La que se cerró otro día lo dice con sus dos fechas: solo con las horas no se
      // entendería.
      expect(
        find.text('Del vie, 13 nov a las 15:33 al sáb, 14 nov a las 14:09'),
        findsOneWidget,
      );
      // Sale elegida la más reciente: abierta, aún sin arqueo.
      expect(find.text('Desde las 08:55'), findsNWidgets(2));
      expect(find.text('Diferencia'), findsNothing);

      await tester.tap(find.text('Faltaron S/ 10.00'));
      await tester.pumpAndSettle();
      expect(find.text('De 09:00 a 19:40'), findsNWidgets(2));
      expect(find.text('Debía haber'), findsOneWidget);
      expect(find.text('S/ 640.00'), findsOneWidget);
      expect(find.text('S/ 630.00'), findsOneWidget);
      expect(find.text('Faltaron S/ 10.00'), findsNWidgets(2));
      expect(find.text('Falta un billete'), findsOneWidget);
      expect(find.text('S/ 310.00'), findsOneWidget);
      // Solo el método con comisión dice lo que se queda su proveedor y lo que llega.
      expect(
        find.text('Comisión estimada S/ 9.15 · te llegan S/ 300.85'),
        findsOneWidget,
      );
      expect(find.textContaining('Comisión estimada'), findsOneWidget);
      // De cada entrada o salida, primero por qué; debajo, a qué hora y quién la anotó.
      expect(find.text('Compra de algodón'), findsOneWidget);
      expect(find.text('11:20 · Lucía Vega'), findsOneWidget);
      expect(find.text('POR MÉTODO'), findsOneWidget);
      expect(find.text('− S/ 20.00'), findsOneWidget);

      // Desde ahí se llega a sus ventas, y de ellas se vuelve aquí.
      await tester.tap(find.text('Ver sus 12 ventas'));
      await tester.pumpAndSettle();
      expect(
        find.text('Aún no se ha cobrado nada en esta caja.'),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.arrow_back).last);
      await tester.pumpAndSettle();
      expect(find.text('ÚLTIMOS 30 DÍAS'), findsOneWidget);
    });

    testWidgets('una caja sin ventas no ofrece verlas', (tester) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cajas anteriores'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cuadró'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Sin ventas'),
            )
            .onPressed,
        isNull,
      );
      expect(find.text('ENTRADAS Y SALIDAS'), findsNothing);
      // Sin nada cobrado tampoco hay métodos: el título no sale solo.
      expect(find.text('POR MÉTODO'), findsNothing);
    });

    testWidgets('con la caja cerrada también se consultan las anteriores', (
      tester,
    ) async {
      await pumpCash(tester, open: false);
      await tester.tap(find.text('Cajas anteriores'));
      await tester.pumpAndSettle();

      expect(find.text('Abierta'), findsNothing);
      // Sale elegida la última que se cerró.
      expect(find.text('Debía haber'), findsOneWidget);
      expect(find.text('Ver sus 12 ventas'), findsOneWidget);
    });

    /// Cobra la cita de Camila con un sérum además, y se queda en «Cobrado».
    Future<void> chargeCamilaWithSerum(WidgetTester tester) async {
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Añadir producto'));
      await tester.pump();
      await tester.tap(find.text('Sérum'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar S/ 220.00'));
      await tester.pumpAndSettle();
    }

    testWidgets('una administradora devuelve parte de una venta, por líneas', (
      tester,
    ) async {
      await pumpCash(tester);
      await chargeCamilaWithSerum(tester);

      await tester.tap(find.text('Devolver una parte'));
      await tester.pumpAndSettle();
      expect(find.text('QUÉ SE DEVUELVE'), findsOneWidget);
      // Sin elegir qué, sin motivo o sin decir cómo vuelve el dinero, no se devuelve.
      expect(enabled(tester, 'Devolver'), isFalse);
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Sérum'));
      await tester.pump();
      await tester.enterText(field('Motivo'), ' Le dio reacción ');
      await tester.pump();
      expect(enabled(tester, 'Devolver'), isFalse);
      await tester.tap(
        find.descendant(
          of: find.byType(SaleFlow),
          matching: find.text('Efectivo'),
        ),
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Devolver'));
      await tester.pumpAndSettle();

      final refund = gateway.refunds.single;
      expect(refund.saleId, 'venta-cita-camila');
      expect(refund.lineIds, ['linea-serum']);
      expect(refund.reason, 'Le dio reacción');
      expect(refund.methodId, FakeCashGateway.cashId);
      expect(refund.toCredit, isFalse);
      // Dice cómo ha quedado, y lo devuelto queda marcado en la venta.
      expect(find.text('Devuelto.'), findsOneWidget);
      expect(find.text('S/ 140.00 vuelven en dinero.'), findsOneWidget);
      expect(find.text('Devuelto'), findsOneWidget);

      // De vuelta en la venta cobrada, ya no queda parte que devolver: solo anularla.
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(find.text('Cobrado.'), findsOneWidget);
      expect(find.text('Devolver una parte'), findsNothing);
      expect(find.text('Anular la venta'), findsOneWidget);

      // Si ahora se anula, lo que vuelve es lo que queda cobrado, no lo que se cobró.
      await tester.tap(find.text('Anular la venta'));
      await tester.pumpAndSettle();
      expect(find.text('CÓMO VUELVEN LOS S/ 80.00'), findsOneWidget);
      // Lo devuelto sigue marcado.
      expect(find.text('Devuelto'), findsOneWidget);
    });

    testWidgets('lo devuelto puede quedar como saldo a favor', (tester) async {
      await pumpCash(tester);
      await chargeCamilaWithSerum(tester);
      await tester.tap(find.text('Devolver una parte'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithText(CheckboxListTile, 'Depilación láser axilas'),
      );
      await tester.enterText(field('Motivo'), 'No se le hizo');
      await tester.pump();
      await tester.tap(find.text('Saldo a favor'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Devolver'));
      await tester.pumpAndSettle();

      expect(gateway.refunds.single.toCredit, isTrue);
      expect(gateway.refunds.single.methodId, isNull);
      expect(find.text('S/ 80.00 pasan a su saldo a favor.'), findsOneWidget);
    });

    testWidgets('no se devuelven todas las líneas: para eso se anula', (
      tester,
    ) async {
      await pumpCash(tester);
      await chargeCamilaWithSerum(tester);
      await tester.tap(find.text('Devolver una parte'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(CheckboxListTile, 'Sérum'));
      await tester.tap(
        find.widgetWithText(CheckboxListTile, 'Depilación láser axilas'),
      );
      await tester.enterText(field('Motivo'), 'Todo');
      await tester.pump();
      await tester.tap(
        find.descendant(
          of: find.byType(SaleFlow),
          matching: find.text('Efectivo'),
        ),
      );
      await tester.pump();

      expect(
        find.text('Para devolverlo todo, la venta se anula.'),
        findsOneWidget,
      );
      expect(enabled(tester, 'Devolver'), isFalse);

      // Se puede salir sin devolver nada.
      await tester.tap(find.text('No devolver nada'));
      await tester.pumpAndSettle();
      expect(find.text('Cobrado.'), findsOneWidget);
      expect(gateway.refunds, isEmpty);
    });

    testWidgets('una venta de una sola línea no tiene parte que devolver', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      expect(find.text('Anular la venta'), findsOneWidget);
      expect(find.text('Devolver una parte'), findsNothing);
    });

    testWidgets('recepción no devuelve parte de una venta', (tester) async {
      await pumpCash(tester, canVoid: false);
      await chargeCamilaWithSerum(tester);

      expect(find.text('Cobrado.'), findsOneWidget);
      expect(find.text('Devolver una parte'), findsNothing);
    });

    testWidgets('un descuento dentro del límite se aplica y se puede quitar', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir descuento'));
      await tester.pump();
      // Sin escribir cuánto, o con más del cien por cien, no se aplica.
      expect(enabled(tester, 'Aplicar'), isFalse);
      await tester.enterText(field('Cuánto'), '120');
      await tester.pump();
      expect(enabled(tester, 'Aplicar'), isFalse);
      await tester.enterText(field('Cuánto'), '10');
      await tester.pump();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      expect(
        gateway.contents['venta-cita-camila']!.discount,
        const SaleDiscount.percent(10),
      );
      expect(find.text('Descuento del 10 %'), findsOneWidget);
      expect(find.text('Descuento (10 %)'), findsOneWidget);
      expect(find.text('− S/ 8.00'), findsOneWidget);
      // La línea sigue enseñando lo que valía.
      expect(
        find.descendant(
          of: find.byType(SaleFlow),
          matching: find.text('S/ 80.00'),
        ),
        findsOneWidget,
      );
      expect(enabled(tester, 'Cobrar S/ 72.00'), isTrue);

      await tester.tap(find.text('Quitar'));
      await tester.pumpAndSettle();
      expect(gateway.contents['venta-cita-camila']!.discount, isNull);
      expect(find.text('Añadir descuento'), findsOneWidget);
      expect(enabled(tester, 'Cobrar S/ 80.00'), isTrue);
    });

    testWidgets('el descuento también puede ser un importe', (tester) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir descuento'));
      await tester.pump();
      await tester.tap(find.text('Importe'));
      await tester.enterText(field('Cuánto'), '5,50');
      await tester.pump();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      expect(
        gateway.contents['venta-cita-camila']!.discount,
        const SaleDiscount.amount(5.5),
      );
      expect(find.text('Descuento de S/ 5.50'), findsOneWidget);
      expect(enabled(tester, 'Cobrar S/ 74.50'), isTrue);
    });

    testWidgets(
      'por encima del límite lo aprueba una administradora con su PIN',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Añadir descuento'));
        await tester.pump();
        await tester.enterText(field('Cuánto'), '20');
        await tester.pump();
        await tester.tap(find.text('Aplicar'));
        await tester.pumpAndSettle();

        // Así no se cobra: no se ve cómo paga, solo cómo aprobarlo.
        expect(
          find.textContaining('pasa del límite del centro'),
          findsOneWidget,
        );
        expect(find.text('CÓMO PAGA'), findsNothing);
        expect(find.textContaining('Cobrar S/'), findsNothing);
        expect(enabled(tester, 'Aprobar el descuento'), isFalse);

        await tester.enterText(field('PIN de administración'), '1234');
        await tester.pump();
        await tester.tap(find.text('Aprobar el descuento'));
        await tester.pumpAndSettle();
        expect(find.text('Ese PIN no es de administración.'), findsOneWidget);
        // El PIN que no ha valido no se queda escrito.
        expect(
          tester
              .widget<TextField>(field('PIN de administración'))
              .controller
              ?.text,
          isEmpty,
        );
        expect(enabled(tester, 'Aprobar el descuento'), isFalse);

        await tester.enterText(
          field('PIN de administración'),
          FakeCashGateway.adminPin,
        );
        await tester.pump();
        await tester.tap(find.text('Aprobar el descuento'));
        await tester.pumpAndSettle();

        expect(gateway.approved, contains('venta-cita-camila'));
        expect(find.textContaining('pasa del límite'), findsNothing);
        expect(enabled(tester, 'Cobrar S/ 64.00'), isTrue);
      },
    );

    testWidgets('un servicio lleva su propio descuento, y se le quita', (
      tester,
    ) async {
      await pumpCash(tester);
      gateway.credit = 30;
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usarlo todo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Descuento'));
      await tester.pump();
      // No se descuenta más de lo que vale el servicio.
      await tester.tap(find.text('Importe'));
      await tester.pump();
      await tester.enterText(field('Cuánto'), '100');
      await tester.pump();
      expect(enabled(tester, 'Aplicar'), isFalse);

      await tester.tap(find.text('Porcentaje'));
      await tester.pump();
      await tester.enterText(field('Cuánto'), '10');
      await tester.pump();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      final content = gateway.contents['venta-cita-camila']!;
      expect(content.serviceDiscounts, {
        'linea-cita-camila': const SaleDiscount.percent(10),
      });
      expect(content.discount, isNull);
      // El saldo a favor se suelta: cuánto cabe depende del nuevo total.
      expect(content.credit, 0);
      // Se dice en su servicio, y sale en los totales.
      expect(find.text('Descuento de S/\u00A08.00'), findsOneWidget);
      expect(find.text('− S/\u00A08.00'), findsOneWidget);
      expect(enabled(tester, 'Cobrar S/\u00A072.00'), isTrue);

      await tester.tap(find.text('Quitar'));
      await tester.pumpAndSettle();
      expect(gateway.contents['venta-cita-camila']!.serviceDiscounts, isEmpty);
      expect(enabled(tester, 'Cobrar S/\u00A080.00'), isTrue);
    });

    testWidgets('un descuento mayor que la venta no entra, y lo dice', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir descuento'));
      await tester.pump();
      await tester.tap(find.text('Importe'));
      await tester.enterText(field('Cuánto'), '500');
      await tester.pump();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Ese descuento no vale'), findsOneWidget);
      expect(gateway.contents, isEmpty);
    });

    testWidgets('al cambiar el descuento se suelta el saldo a favor', (
      tester,
    ) async {
      await pumpCash(tester);
      gateway.credit = 30;
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usarlo todo'));
      await tester.pumpAndSettle();
      expect(gateway.contents['venta-cita-camila']!.credit, 30);

      await tester.tap(find.text('Añadir descuento'));
      await tester.pump();
      await tester.enterText(field('Cuánto'), '10');
      await tester.pump();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      final content = gateway.contents['venta-cita-camila']!;
      expect(content.discount, const SaleDiscount.percent(10));
      expect(content.credit, 0);
      // Y al usar el saldo después, el descuento sigue ahí.
      await tester.tap(find.text('Usarlo todo'));
      await tester.pumpAndSettle();
      expect(
        gateway.contents['venta-cita-camila']!.discount,
        const SaleDiscount.percent(10),
      );
      expect(gateway.contents['venta-cita-camila']!.credit, 30);
    });

    testWidgets(
      'sin tocar nada se da la boleta a nombre de la clienta, con su DNI',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();

        // En una línea, sin campos ni tipos de documento que elegir.
        expect(find.text('COMPROBANTE'), findsOneWidget);
        expect(
          find.text('A nombre de Camila Paredes Ríos · DNI 45678903'),
          findsOneWidget,
        );
        expect(find.text('CE'), findsNothing);
        expect(find.text('Número de DNI'), findsNothing);
        await tester.tap(find.text('Cobrar S/ 80.00'));
        await tester.pumpAndSettle();

        final document = gateway.payments.single.document!;
        expect(document.typeCode, 'BOLETA');
        expect(document.buyer!.documentType, 'DNI');
        expect(document.buyer!.documentNumber, '45678903');
        expect(document.buyer!.name, 'Camila Paredes Ríos');
      },
    );

    testWidgets('sus datos se quitan y la boleta va sin datos de nadie', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quitar sus datos'));
      await tester.pump();
      expect(find.text('Sin datos de quien compra.'), findsOneWidget);
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      expect(gateway.payments.single.document!.buyer, isNull);
    });

    testWidgets('se pueden cambiar sus datos; otro documento solo si se pide', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quitar sus datos'));
      await tester.pump();
      await tester.tap(find.text('Poner sus datos'));
      await tester.pump();
      // Llegan escritos, y el DNI es opcional.
      expect(find.text('45678903'), findsOneWidget);
      expect(find.text('DNI (opcional)'), findsOneWidget);
      expect(find.text('CE'), findsNothing);
      await tester.tap(find.text('Otro documento'));
      await tester.pump();
      await tester.tap(find.text('CE'));
      await tester.pump();
      await tester.enterText(field('CE (opcional)'), ' 001234567 ');
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      final buyer = gateway.payments.single.document!.buyer!;
      expect(buyer.documentType, 'CE');
      expect(buyer.documentNumber, '001234567');
      expect(buyer.name, 'Camila Paredes Ríos');
    });

    testWidgets('la factura pide el RUC y la razón social', (tester) async {
      await pumpCash(tester);
      // La cita de Elena: no tiene datos fiscales guardados.
      gateway.paidSales.add('venta-cita-camila');
      gateway.price = 120;
      await tester.runAsync(
        () async =>
            ProviderScope.containerOf(tester.element(find.byType(CashScreen)))
                .invalidate(pendingChargesProvider),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Factura'));
      await tester.pump();
      expect(
        find.textContaining('Factura: hace falta el documento'),
        findsOneWidget,
      );
      expect(enabled(tester, 'Dar por cobrada'), isFalse);
      await tester.enterText(field('Número de RUC'), '20123456789');
      await tester.pump();
      expect(enabled(tester, 'Dar por cobrada'), isFalse);
      await tester.enterText(field('Razón social'), ' Acme SAC ');
      await tester.pump();
      await tester.tap(find.text('Dar por cobrada'));
      await tester.pumpAndSettle();

      final document = gateway.payments.single.document!;
      expect(document.typeCode, 'FACTURA');
      expect(document.buyer!.documentType, 'RUC');
      expect(document.buyer!.documentNumber, '20123456789');
      expect(document.buyer!.name, 'Acme SAC');
      expect(document.buyer!.address, isEmpty);
    });

    testWidgets('si tiene datos fiscales guardados, la factura llega rellena', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Factura'));
      await tester.pump();
      expect(find.text('Estudio Paredes SAC'), findsOneWidget);
      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      final buyer = gateway.payments.single.document!.buyer!;
      expect(buyer.documentType, 'RUC');
      expect(buyer.documentNumber, '20123456789');
      expect(buyer.name, 'Estudio Paredes SAC');
      expect(buyer.address, 'Av. Larco 123');

      // Al cobrar se ve qué comprobante se pidió y a nombre de quién, para emitirlo fuera.
      expect(find.text('COMPROBANTE'), findsOneWidget);
      expect(
        find.text('Estudio Paredes SAC · RUC 20123456789'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Se emite fuera de la app y se entrega aparte: el ticket no lo sustituye.',
        ),
        findsOneWidget,
      );
      // En la caja no hay nada que anotar de él.
      expect(find.textContaining('sin número'), findsNothing);
    });

    testWidgets('una boleta grande pide el documento de quien compra', (
      tester,
    ) async {
      await pumpCash(tester);
      gateway.price = 800;
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Boleta de venta de más de S/ 700.00: hace falta el documento de quien compra.',
        ),
        findsOneWidget,
      );
      // El de Camila ya llega escrito; sin él no se cobra.
      expect(enabled(tester, 'Cobrar S/ 800.00'), isTrue);
      await tester.enterText(field('Número de DNI'), '');
      await tester.pump();
      expect(enabled(tester, 'Cobrar S/ 800.00'), isFalse);
      expect(find.text('Quitar sus datos'), findsNothing);
    });

    testWidgets('si el servidor no da por bueno el documento, lo dice', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Factura'));
      await tester.pump();
      gateway.failure = const CashFailure(CashFailureReason.buyerInvalid);

      await tester.tap(find.text('Cobrar S/ 80.00'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Los datos de quien compra no valen'),
        findsOneWidget,
      );
      expect(paid, 0);
    });

    testWidgets('si el adelanto lo cubre todo, se da por cobrada sin pago', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').last);
      await tester.pumpAndSettle();

      expect(find.text('Adelanto ya pagado'), findsOneWidget);
      expect(find.textContaining('no hay nada que cobrar'), findsOneWidget);
      expect(find.text('CÓMO PAGA'), findsNothing);
      await tester.tap(find.text('Dar por cobrada'));
      await tester.pumpAndSettle();

      expect(gateway.payments.single.payments, isEmpty);
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(find.text('Elena Vargas Soto'), findsNothing);
    });

    testWidgets(
      'si la caja se cierra desde otra tablet mientras se cobra, lo dice',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Cobrar').first);
        await tester.pumpAndSettle();
        await tester.enterText(field('Entrega en efectivo'), '80');
        await tester.pump();
        gateway.failure = const CashFailure(CashFailureReason.closed);

        await tester.tap(find.text('Cobrar S/ 80.00'));
        await tester.pumpAndSettle();

        expect(
          find.text('La caja está cerrada. Hay que abrirla para seguir.'),
          findsOneWidget,
        );
        expect(paid, 0);
        // Lo escrito sigue ahí.
        expect(find.text('80'), findsOneWidget);
      },
    );

    testWidgets('una salida de efectivo se anota con su motivo', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Entrada o salida de efectivo'));
      await tester.pumpAndSettle();

      // Sin motivo no se anota.
      await tester.enterText(field('Importe'), '35');
      await tester.pump();
      expect(enabled(tester, 'Anotar'), isFalse);
      await tester.enterText(field('Motivo'), ' Cambio para el taxi ');
      await tester.pump();
      await tester.tap(find.text('Anotar'));
      await tester.pumpAndSettle();

      expect(gateway.movements.single, (
        incoming: false,
        amount: 35.0,
        reason: 'Cambio para el taxi',
      ));
      expect(find.text('S/ 165.00'), findsOneWidget);
    });

    testWidgets(
      'al cerrar se cuenta el efectivo y la diferencia queda a la vista',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Cerrar la caja').first);
        await tester.pumpAndSettle();

        expect(find.text('Debería haber'), findsOneWidget);
        // De dónde sale la cifra: el fondo y lo cobrado. Lo que no ha habido no se enseña.
        expect(find.text('Fondo'), findsOneWidget);
        expect(find.text('Cobrado en efectivo'), findsOneWidget);
        expect(find.text('Entradas'), findsNothing);
        expect(find.text('Salidas'), findsNothing);
        expect(find.text('Devuelto en efectivo'), findsNothing);
        expect(find.text('S/ 200.00'), findsWidgets);
        await tester.enterText(field('Efectivo contado'), '190');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Cerrar la caja'));
        await tester.pumpAndSettle();

        expect(gateway.countedAtClosing, 190);
        expect(find.text('Caja cerrada'), findsOneWidget);
        expect(find.text('Faltan S/ 10.00.'), findsOneWidget);

        // Vista la diferencia, la pantalla vuelve a ofrecer abrirla.
        await tester.tap(find.text('Listo'));
        await tester.pumpAndSettle();
        expect(find.text('La caja está cerrada.'), findsOneWidget);
      },
    );

    testWidgets(
      'al cerrar, una salida del día se ve restada de lo que debería haber',
      (tester) async {
        await pumpCash(tester);
        await tester.tap(find.text('Entrada o salida de efectivo'));
        await tester.pumpAndSettle();
        await tester.enterText(field('Importe'), '35');
        await tester.enterText(field('Motivo'), 'Cambio para el taxi');
        await tester.pump();
        await tester.tap(find.text('Anotar'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Cerrar la caja').first);
        await tester.pumpAndSettle();

        expect(find.text('Salidas'), findsOneWidget);
        expect(find.text('− S/ 35.00'), findsOneWidget);
        expect(find.text('Entradas'), findsNothing);
        // El fondo de 200 menos la salida: lo dice el cierre, y la caja de detrás.
        expect(find.text('S/ 165.00'), findsWidgets);
      },
    );

    testWidgets('con el teclado en pantalla el cobro no se descuadra', (
      tester,
    ) async {
      await pumpCash(tester);
      await tester.tap(find.text('Cobrar').first);
      await tester.pumpAndSettle();

      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(field('Entrega en efectivo'), findsOneWidget);
    });
  });
}
