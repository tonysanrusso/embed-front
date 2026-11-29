import 'package:embed_staff/features/booking/domain/model/client_booking.dart';
import 'package:embed_staff/features/booking/domain/model/move_line.dart';
import 'package:embed_staff/features/booking/application/booking_ports.dart';
import 'package:embed_staff/features/booking/application/move_controller.dart';
import 'package:embed_staff/features/booking/domain/model/booking_failure.dart';
import 'package:embed_staff/features/booking/presentation/move_appointment_flow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import 'support/booking_fakes.dart';

/// «Cambiar la cita»: su lógica y su pantalla, con un servidor de mentira. La cita es la de
/// Camila, hoy miércoles a las 10:00.
void main() {
  setUpAll(loadAppFonts);

  late FakeBookingGateway gateway;

  group('lógica', () {
    late ProviderContainer container;

    setUp(() {
      gateway = FakeBookingGateway();
      container = ProviderContainer(
        retry: noRetry,
        overrides: [bookingGatewayProvider.overrideWithValue(gateway)],
      );
      addTearDown(container.dispose);
    });

    MoveController controller() {
      container.listen(moveControllerProvider(camilaAtTen), (_, _) {});
      return container.read(moveControllerProvider(camilaAtTen).notifier);
    }

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('su propia hora sale libre, pero elegirla no es moverla', () async {
      final move = controller();
      await settle();
      final state = container.read(moveControllerProvider(camilaAtTen));
      expect(state.offer!.slots.map((slot) => slot.startMinute), contains(600));

      move.pickSlot(state.offer!.slots.firstWhere((s) => s.startMinute == 600));
      expect(move.canMove, isFalse);
      await move.move();
      expect(gateway.moved, isEmpty);

      move.pickSlot(state.offer!.slots.firstWhere((s) => s.startMinute == 780));
      expect(move.canMove, isTrue);
      await move.move();
      expect(gateway.moved.single.appointmentId, 'cita-camila');
      expect(gateway.moved.single.slot.startMinute, 13 * 60);
      expect(container.read(moveControllerProvider(camilaAtTen)).moved, isTrue);
    });

    test(
      'con otra profesional, su hora llega elegida y se guarda sin moverla',
      () async {
        final move = controller();
        await settle();
        expect(move.linesChanged, isFalse);

        // Es el mismo servicio de la cita, con Lucía en vez de con Marta.
        move.replaceLine(
          0,
          const MoveLine(
            serviceId: 'manicure',
            serviceName: 'Manicure semipermanente',
            professionalId: 'lucia',
            professionalName: 'Lucía Fernández',
          ),
        );
        await settle();
        final state = container.read(moveControllerProvider(camilaAtTen));
        expect(move.linesChanged, isTrue);
        expect(state.lines.single.lineId, 'linea-1');
        expect(gateway.searchedLines.last.single.professionalId, 'lucia');
        // Ya no es lo que se reservó: toma el precio de hoy.
        expect(state.offer!.total, 80);
        expect(state.slot?.startMinute, 10 * 60);
        expect(move.canMove, isTrue);

        await move.move();
        expect(gateway.moved.single.slot.startMinute, 10 * 60);
        expect(gateway.movedLines.single.single.professionalId, 'lucia');
        expect(gateway.movedLines.single.single.lineId, 'linea-1');
      },
    );

    test('se añade un servicio y se quita, pero nunca el último', () async {
      final move = controller();
      await settle();
      const extra = MoveLine(
        serviceId: 'laser',
        variantId: 'legs',
        serviceName: 'Depilación láser · Piernas completas',
        professionalId: 'lucia',
        professionalName: 'Lucía Fernández',
      );
      move.addLine(extra);
      await settle();
      var state = container.read(moveControllerProvider(camilaAtTen));
      expect(state.lines, hasLength(2));
      // El que ya tenía conserva su precio; el nuevo, el de hoy.
      expect(state.offer!.quotes.map((quote) => quote.price), [65, 80]);
      expect(state.lines.last.lineId, isNull);

      move.removeLine(0);
      await settle();
      state = container.read(moveControllerProvider(camilaAtTen));
      expect(state.lines.single.serviceId, 'laser');
      move.removeLine(0);
      await settle();
      expect(
        container.read(moveControllerProvider(camilaAtTen)).lines,
        hasLength(1),
      );

      // De vuelta a como estaba no hay nada que guardar.
      move
        ..addLine(camilaAtTen.lines.single)
        ..removeLine(0);
      await settle();
      expect(move.linesChanged, isFalse);
      expect(move.canMove, isFalse);
    });

    test('a la misma hora de otro día sí es moverla', () async {
      final move = controller();
      await settle();
      gateway.freeMinutes = [10 * 60, 11 * 60];

      await move.showDay(DateTime.utc(2026, 11, 19));
      final state = container.read(moveControllerProvider(camilaAtTen));
      expect(gateway.searchedDays.last, DateTime.utc(2026, 11, 19));
      expect(state.slot, isNull);

      move.pickSlot(state.offer!.slots.first);
      expect(move.canMove, isTrue);
    });

    test('si la hora se ocupa, la cita se queda donde estaba', () async {
      final move = controller();
      await settle();
      move.pickSlot(
        container
            .read(moveControllerProvider(camilaAtTen))
            .offer!
            .slots
            .firstWhere((slot) => slot.startMinute == 11 * 60),
      );
      gateway.freeMinutes = [9 * 60, 11 * 60 + 15, 13 * 60];

      await move.move();

      final state = container.read(moveControllerProvider(camilaAtTen));
      expect(gateway.moved, isEmpty);
      expect(state.moved, isFalse);
      expect(state.goneMinute, 11 * 60);
      expect(state.slot, isNull);
    });

    test('si la cita ya no se puede mover, lo dice', () async {
      final move = controller();
      await settle();
      move.pickSlot(
        container.read(moveControllerProvider(camilaAtTen)).offer!.slots.first,
      );
      gateway.failure = const BookingFailure(BookingFailureReason.notMovable);

      await move.move();

      expect(
        container.read(moveControllerProvider(camilaAtTen)).failure?.reason,
        BookingFailureReason.notMovable,
      );
    });
  });

  group('pantalla', () {
    late int closed;
    late int moved;
    final movedTo = <(DateTime, int)>[];

    Future<void> pumpFlow(WidgetTester tester) async {
      useTabletScreen(tester);
      gateway = FakeBookingGateway();
      closed = 0;
      moved = 0;
      movedTo.clear();
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [bookingGatewayProvider.overrideWithValue(gateway)],
          child: inApp(
            MoveAppointmentFlow(
              appointment: camilaAtTen,
              today: wednesday,
              walkInLabel: 'Clienta de paso',
              onClose: () => closed++,
              onMoved: (day, startMinute) {
                moved++;
                movedTo.add((day, startMinute));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('se elige otra hora del mismo día y se mueve', (tester) async {
      await pumpFlow(tester);
      expect(find.text('Camila Paredes Ríos'), findsOneWidget);
      expect(find.text('Ahora: mié, 18 nov, de 10:00 a 10:45'), findsOneWidget);
      expect(find.text('Manicure semipermanente'), findsOneWidget);
      expect(find.text('Elige la hora.'), findsOneWidget);

      // La hora que ya tiene se ve, pero no es un cambio.
      await tester.tap(find.text('10:00'));
      await tester.pump();
      expect(find.text('Así es como ya está.'), findsOneWidget);

      await tester.tap(find.text('13:00'));
      await tester.pump();
      expect(find.text('De 13:00 a 13:45'), findsOneWidget);
      // Y dónde: al cambiar de hora puede cambiar el espacio.
      expect(find.text('Cabina 2'), findsOneWidget);
      // Dentro del mismo día no hay aviso de falta.
      expect(find.textContaining('cuenta como falta'), findsNothing);

      await tester.tap(find.text('Guardar los cambios'));
      await tester.pumpAndSettle();

      expect(moved, 1);
      // Se dice adónde ha ido: su hora de antes queda libre para quien espera.
      expect(movedTo.single, (wednesday, 13 * 60));
      expect(gateway.moved.single.slot.startMinute, 13 * 60);
    });

    testWidgets('al cambiarla, también avisa si se cruza con otra cita suya', (
      tester,
    ) async {
      await pumpFlow(tester);
      // De quien ya no atiende no se sabe el nombre: basta con la hora.
      gateway.clientBookings = const [
        ClientBooking(
          startMinute: 13 * 60 + 30,
          endMinute: 14 * 60,
          professionalIds: ['ya-no-trabaja'],
        ),
      ];
      // Otro día, para que se vuelvan a pedir las horas con esa cita.
      await tester.tap(find.byTooltip('Día siguiente'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('13:00'));
      await tester.pump();
      expect(
        find.text(
          'Ya tiene cita de 13:30 a 14:00 ese día. '
          'Si es a propósito, dos servicios a la vez, sigue adelante.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('se le cambia quién la atiende y se le añade un servicio', (
      tester,
    ) async {
      await pumpFlow(tester);
      // Cada servicio dice lo que cuesta, y el total es el que queda.
      expect(find.text('S/\u00A065.00'), findsNWidgets(2));
      // Con un solo servicio no hay cómo quitarlo.
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.close).last,
            )
            .onPressed,
        isNull,
      );

      // Añadir: el láser lo hacen las dos y tiene variantes, así que se elige todo.
      await tester.tap(find.text('Añadir otro servicio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Depilación láser'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Piernas completas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lucía Fernández'));
      await tester.pumpAndSettle();
      expect(find.text('Depilación láser · Piernas completas'), findsOneWidget);
      expect(find.text('S/\u00A080.00'), findsOneWidget);
      expect(find.text('S/\u00A0145.00'), findsOneWidget);
      // La cita sigue cabiendo donde estaba: su hora llega elegida.
      expect(find.text('Así es como ya está.'), findsNothing);
      expect(find.text('Elige la hora.'), findsNothing);

      await tester.tap(find.text('Guardar los cambios'));
      await tester.pumpAndSettle();
      expect(moved, 1);
      expect(movedTo.single, (wednesday, 10 * 60));
      final saved = gateway.movedLines.single;
      expect(saved.map((line) => line.lineId), ['linea-1', null]);
      expect(saved.last.variantId, 'legs');
      expect(saved.last.professionalId, 'lucia');
    });

    testWidgets(
      'cambiar un servicio que solo hace una persona abre el panel y no se cierra solo',
      (tester) async {
        await pumpFlow(tester);
        // La manicura no tiene variantes y solo la hace Marta: aun así se pregunta.
        await tester.tap(find.text('Cambiar'));
        await tester.pumpAndSettle();
        expect(find.text('¿CON QUIÉN?'), findsOneWidget);
        expect(find.text('Marta Díaz'), findsWidgets);

        // Desde ahí se vuelve a la lista para cambiar de servicio; tocar uno sin nada que
        // preguntar lo deja elegido, aunque sus opciones ya estuvieran cargadas.
        await tester.tap(find.byTooltip('¿QUÉ SERVICIO?'));
        await tester.pumpAndSettle();
        expect(find.text('¿QUÉ SERVICIO?'), findsWidgets);
        await tester.tap(
          find.descendant(
            of: find.byType(ListTile),
            matching: find.text('Manicure semipermanente'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('¿CON QUIÉN?'), findsNothing);
        expect(find.text('¿QUÉ SERVICIO?'), findsNothing);
        expect(closed, 0);
      },
    );

    testWidgets('a otro día avisa de que puede contar como falta', (
      tester,
    ) async {
      await pumpFlow(tester);

      await tester.tap(find.byTooltip('Día siguiente'));
      await tester.pumpAndSettle();

      expect(find.text('jueves, 19 de noviembre'), findsOneWidget);
      expect(find.textContaining('cuenta como falta'), findsOneWidget);
      // En otro día su hora de hoy no sale como libre.
      expect(find.text('10:00'), findsNothing);
      // No se va a días que ya han pasado.
      await tester.tap(find.byTooltip('Día anterior'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Día anterior'));
      await tester.pumpAndSettle();
      expect(find.text('miércoles, 18 de noviembre'), findsOneWidget);
    });

    testWidgets(
      'si la hora se ocupa propone las cercanas, sin la que ya tiene',
      (tester) async {
        await pumpFlow(tester);
        await tester.tap(find.text('11:00'));
        await tester.pump();
        gateway.freeMinutes = [9 * 60, 11 * 60 + 15, 13 * 60];

        await tester.tap(find.text('Guardar los cambios'));
        await tester.pumpAndSettle();

        expect(moved, 0);
        expect(find.text('Ese hueco ya no está libre'), findsOneWidget);
        expect(
          find.text(
            'Se ha ocupado mientras la cambiabas. La cita sigue como estaba.',
          ),
          findsOneWidget,
        );
        // Las 10:00, que es donde ya está, no se ofrecen como destino.
        expect(find.text('Ponerla aquí'), findsNWidgets(3));

        await tester.tap(find.text('Ponerla aquí').first);
        await tester.pumpAndSettle();

        expect(moved, 1);
        expect(gateway.moved.single.slot.startMinute, 11 * 60 + 15);
      },
    );

    testWidgets('se puede salir sin cambiar nada', (tester) async {
      await pumpFlow(tester);

      await tester.tap(find.byTooltip('Cerrar sin cambiar nada'));

      expect(closed, 1);
      expect(gateway.moved, isEmpty);
    });
  });
}
