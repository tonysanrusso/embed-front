import 'package:embed_staff/core/phone/phone_prefix.dart';
import 'package:embed_staff/features/booking/domain/model/freed_slot.dart';
import 'package:embed_staff/features/booking/application/booking_ports.dart';
import 'package:embed_staff/features/booking/application/client_form_error.dart';
import 'package:embed_staff/features/booking/application/client_picker_controller.dart';
import 'package:embed_staff/features/booking/application/draft_controller.dart';
import 'package:embed_staff/features/booking/domain/model/booking_failure.dart';
import 'package:embed_staff/features/booking/domain/model/booking_line.dart';
import 'package:embed_staff/features/booking/domain/model/booking_series.dart';
import 'package:embed_staff/features/booking/domain/model/phone_number.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embed_shared/api/no_retry.dart';

import 'support/booking_fakes.dart';

/// Los dos pasos de la reserva, sin pantallas y con un servidor de mentira.
void main() {
  group('el hueco que deja una cita', () {
    final freed = FreedSlot(
      day: wednesday,
      startMinute: 10 * 60,
      endMinute: 11 * 60,
      professionalByService: const {'manicure': 'marta'},
    );

    test('solo sirve si sigue por delante', () {
      expect(freed.isAhead(today: wednesday, nowMinute: 9 * 60), isTrue);
      expect(freed.isAhead(today: wednesday, nowMinute: 10 * 60), isFalse);
      expect(freed.isAhead(today: wednesday, nowMinute: 15 * 60), isFalse);
      final tuesday = wednesday.subtract(const Duration(days: 1));
      final thursday = wednesday.add(const Duration(days: 1));
      expect(freed.isAhead(today: tuesday, nowMinute: 23 * 60), isTrue);
      expect(freed.isAhead(today: thursday, nowMinute: 0), isFalse);
    });

    test('no queda libre si la cita se mueve a una hora que lo pisa', () {
      expect(
        freed.stillTakenAt(day: wednesday, startMinute: 10 * 60 + 30),
        isTrue,
      );
      expect(
        freed.stillTakenAt(day: wednesday, startMinute: 9 * 60 + 30),
        isTrue,
      );
      expect(freed.stillTakenAt(day: wednesday, startMinute: 11 * 60), isFalse);
      expect(freed.stillTakenAt(day: wednesday, startMinute: 9 * 60), isFalse);
      // El mismo día dicho por un selector, que no lleva la zona de la sede.
      expect(
        freed.stillTakenAt(
          day: DateTime(wednesday.year, wednesday.month, wednesday.day),
          startMinute: 10 * 60 + 30,
        ),
        isTrue,
      );
      // A la misma hora de otro día sí queda libre.
      expect(
        freed.stillTakenAt(
          day: wednesday.add(const Duration(days: 1)),
          startMinute: 10 * 60,
        ),
        isFalse,
      );
    });
  });

  late FakeBookingGateway gateway;
  late ProviderContainer container;

  setUp(() {
    gateway = FakeBookingGateway();
    container = ProviderContainer(
      retry: noRetry,
      overrides: [bookingGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);
  });

  /// Deja pasar la pausa de escritura y las respuestas pendientes.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 350));

  group('teléfono', () {
    test('se guarda sin separadores y exige el prefijo del país', () {
      expect(PhoneNumber.normalize('+51 987 654 321'), '+51987654321');
      expect(PhoneNumber.normalize('+51 (987) 654-321'), '+51987654321');
      expect(PhoneNumber.normalize('987654321'), isNull);
      expect(PhoneNumber.normalize('+51 abc'), isNull);
    });
  });

  group('elegir la clienta', () {
    ClientPickerController picker() {
      // Se mantiene escuchado para que no se libere entre llamadas.
      container.listen(clientPickerControllerProvider, (_, _) {});
      return container.read(clientPickerControllerProvider.notifier);
    }

    test(
      'busca cuando se deja de escribir, y solo lo último escrito',
      () async {
        final controller = picker();

        controller.search('c');
        expect(
          container.read(clientPickerControllerProvider).hasQuery,
          isFalse,
        );
        controller.search('ca');
        controller.search('cami');
        await settle();

        expect(gateway.searches, ['cami']);
        final state = container.read(clientPickerControllerProvider);
        expect(state.searching, isFalse);
        expect(state.results.single.fullName, 'Camila Paredes Ríos');
      },
    );

    test(
      'a un teléfono sin prefijo se le pone el del país del centro',
      () async {
        final peru = ProviderContainer(
          retry: noRetry,
          overrides: [
            bookingGatewayProvider.overrideWithValue(gateway),
            phonePrefixProvider.overrideWithValue('+51'),
          ],
        );
        addTearDown(peru.dispose);
        peru.listen(clientPickerControllerProvider, (_, _) {});

        final client = await peru
            .read(clientPickerControllerProvider.notifier)
            .register(fullName: 'Rosa', phone: '911 111 111');

        expect(client, isNotNull);
        expect(gateway.registered.single.phone, '+51911111111');
      },
    );

    test('no da de alta sin nombre o con un teléfono sin prefijo', () async {
      final controller = picker();

      expect(
        await controller.register(fullName: ' ', phone: '+51911111111'),
        isNull,
      );
      expect(
        container.read(clientPickerControllerProvider).formError,
        ClientFormError.nameRequired,
      );
      expect(
        await controller.register(fullName: 'Rosa', phone: '911111111'),
        isNull,
      );
      expect(
        container.read(clientPickerControllerProvider).formError,
        ClientFormError.phoneInvalid,
      );
      expect(gateway.registered, isEmpty);
    });

    test('pulsar dos veces seguidas da de alta una sola vez', () async {
      final controller = picker();

      final both = await Future.wait([
        controller.register(fullName: 'Rosa', phone: '+51911111111'),
        controller.register(fullName: 'Rosa', phone: '+51911111111'),
      ]);

      expect(both.nonNulls, hasLength(1));
      expect(gateway.registered, hasLength(1));
    });

    test('avisa si el teléfono ya es de otra clienta y deja seguir', () async {
      final controller = picker();

      final first = await controller.register(
        fullName: 'Camila Paredes',
        phone: '+51 987 654 321',
      );
      expect(first, isNull);
      expect(
        container.read(clientPickerControllerProvider).duplicates.single.id,
        'camila',
      );
      expect(gateway.registered, isEmpty);

      // Al corregir el teléfono el aviso desaparece.
      controller.formChanged();
      expect(
        container.read(clientPickerControllerProvider).duplicates,
        isEmpty,
      );

      // Es otra persona que comparte teléfono: se da de alta igualmente.
      final second = await controller.register(
        fullName: 'Camila Paredes',
        phone: '+51 987 654 321',
        confirmedNew: true,
      );
      expect(second?.phone, '+51987654321');
      expect(gateway.registered.single.fullName, 'Camila Paredes');
    });
  });

  group('atender sin cita y repetir', () {
    const line = BookingLine(service: manicure, professional: marta);
    test('si cabe ahora, queda elegido; y se registra sin clienta', () async {
      final DraftKey key = (
        clientId: null,
        day: wednesday,
        walkIn: true,
        wantedMinute: null,
      );
      container.listen(draftControllerProvider(key), (_, _) {});
      final controller = container.read(draftControllerProvider(key).notifier);
      await settle();
      controller.addLine(line);
      await settle();
      var state = container.read(draftControllerProvider(key));
      expect(state.offer?.startsNow, isTrue);
      expect(state.slot?.startMinute, 10 * 60 + 7);
      expect(state.canBook, isTrue);

      await controller.book();
      state = container.read(draftControllerProvider(key));
      expect(state.booked, isTrue);
      expect(gateway.booked, isEmpty);
      expect(gateway.attended.single.clientId, isNull);
      expect(gateway.attended.single.slot.startMinute, 10 * 60 + 7);
    });

    test('si ahora no cabe, no elige nada: hay que decir a qué hora', () async {
      gateway.nowMinute = null;
      final DraftKey key = (
        clientId: camila.id,
        day: wednesday,
        walkIn: true,
        wantedMinute: null,
      );
      container.listen(draftControllerProvider(key), (_, _) {});
      final controller = container.read(draftControllerProvider(key).notifier);
      await settle();
      controller.addLine(line);
      await settle();
      final state = container.read(draftControllerProvider(key));
      expect(state.offer?.startsNow, isFalse);
      expect(state.slot, isNull);
      expect(state.canBook, isFalse);
    });

    test(
      'una cita que se repite enseña cómo ha salido antes de cerrar',
      () async {
        gateway.seriesSkipped = {2};
        final DraftKey key = (
          clientId: camila.id,
          day: wednesday,
          walkIn: false,
          wantedMinute: null,
        );
        container.listen(draftControllerProvider(key), (_, _) {});
        final controller = container.read(
          draftControllerProvider(key).notifier,
        );
        await settle();
        controller.addLine(line);
        await settle();
        controller
          ..pickSlot(
            container.read(draftControllerProvider(key)).offer!.slots[1],
          )
          ..repeat(const Repeat(everyWeeks: 4, occurrences: 6));
        await controller.book();

        final state = container.read(draftControllerProvider(key));
        expect(gateway.booked, isEmpty);
        expect(gateway.series.single.repeat.everyWeeks, 4);
        // No se cierra sola: primero se ve cuáles no cabían.
        expect(state.booked, isFalse);
        expect(state.series?.booked, 5);
        expect(state.series?.occurrences[2].notBooked, isNotNull);
        expect(
          const Repeat(everyWeeks: 4, occurrences: 6).lastDay(wednesday),
          DateTime.utc(2027, 4, 7),
        );
      },
    );
  });

  group('preparar la cita', () {
    const line = BookingLine(service: manicure, professional: marta);
    final DraftKey draftKey = (
      clientId: camila.id,
      day: wednesday,
      walkIn: false,
      wantedMinute: null,
    );

    DraftController draft() {
      container.listen(draftControllerProvider(draftKey), (_, _) {});
      return container.read(draftControllerProvider(draftKey).notifier);
    }

    test(
      'abierta desde un rato libre, esa hora llega elegida si la cita cabe',
      () async {
        final DraftKey key = (
          clientId: camila.id,
          day: wednesday,
          walkIn: false,
          wantedMinute: 11 * 60 + 15,
        );
        container.listen(draftControllerProvider(key), (_, _) {});
        final controller = container.read(
          draftControllerProvider(key).notifier,
        );
        await settle();
        controller.addLine(line);
        await settle();
        var state = container.read(draftControllerProvider(key));
        expect(state.slot?.startMinute, 11 * 60 + 15);
        expect(state.wantedMissed, isFalse);
        expect(state.canBook, isTrue);

        // En otro día esa hora ya no se busca; de vuelta en el suyo, sí.
        await controller.showDay(DateTime.utc(2026, 11, 19));
        state = container.read(draftControllerProvider(key));
        expect(state.slot, isNull);
        expect(state.wantedMinute, isNull);
        expect(state.wantedMissed, isFalse);
        await controller.showDay(wednesday);
        expect(
          container.read(draftControllerProvider(key)).slot?.startMinute,
          11 * 60 + 15,
        );
      },
    );

    test(
      'si a la hora que se tocó la cita no cabe, lo dice y no elige otra',
      () async {
        final DraftKey key = (
          clientId: camila.id,
          day: wednesday,
          walkIn: false,
          wantedMinute: 10 * 60,
        );
        container.listen(draftControllerProvider(key), (_, _) {});
        final controller = container.read(
          draftControllerProvider(key).notifier,
        );
        await settle();
        expect(
          container.read(draftControllerProvider(key)).wantedMissed,
          isFalse,
        );
        controller.addLine(line);
        await settle();
        final state = container.read(draftControllerProvider(key));
        expect(state.slot, isNull);
        expect(state.wantedMissed, isTrue);
        expect(state.canBook, isFalse);
      },
    );

    test('al añadir un servicio trae sus horas, y al cambiar la cita suelta la elegida', () async {
      final controller = draft();
      await settle();
      expect(
        container.read(draftControllerProvider(draftKey)).catalog,
        isNotNull,
      );

      controller.addLine(line);
      await settle();
      var state = container.read(draftControllerProvider(draftKey));
      expect(state.offer?.total, 65);
      expect(state.offer?.slots.length, 5);
      expect(state.canBook, isFalse);

      controller.pickSlot(state.offer!.slots[1]);
      expect(container.read(draftControllerProvider(draftKey)).canBook, isTrue);

      // Otro día: la hora elegida ya no vale y se piden las de ese día.
      await controller.showDay(DateTime.utc(2026, 11, 19));
      state = container.read(draftControllerProvider(draftKey));
      expect(state.slot, isNull);
      expect(gateway.searchedDays.last, DateTime.utc(2026, 11, 19));

      // Sin servicios no hay nada que ofrecer.
      controller.removeLine(0);
      await settle();
      expect(container.read(draftControllerProvider(draftKey)).offer, isNull);
    });

    test(
      'reserva en la hora elegida, con la nota sin espacios sobrantes',
      () async {
        final controller = draft()..addLine(line);
        await settle();
        controller.pickSlot(
          container.read(draftControllerProvider(draftKey)).offer!.slots[1],
        );

        await controller.book(notes: '  ');

        expect(
          container.read(draftControllerProvider(draftKey)).booked,
          isTrue,
        );
        expect(gateway.booked.single.clientId, 'camila');
        expect(gateway.booked.single.slot.startMinute, 11 * 60);
      },
    );

    test(
      'si otra tablet ocupa la hora, no reserva y propone las más cercanas',
      () async {
        final controller = draft()..addLine(line);
        await settle();
        controller.pickSlot(
          container.read(draftControllerProvider(draftKey)).offer!.slots[1],
        );
        // Mientras se decide, otra tablet se lleva las 11:00.
        gateway.freeMinutes = [9 * 60, 11 * 60 + 15, 13 * 60, 15 * 60 + 30];

        await controller.book();

        final state = container.read(draftControllerProvider(draftKey));
        expect(state.booked, isFalse);
        expect(gateway.booked, isEmpty);
        expect(state.goneMinute, 11 * 60);
        expect(state.slot, isNull);
        expect(
          state.offer!
              .nearestTo(state.goneMinute!, count: 2)
              .map((s) => s.startMinute),
          [11 * 60 + 15, 9 * 60],
        );

        controller.showAllSlots();
        expect(
          container.read(draftControllerProvider(draftKey)).goneMinute,
          isNull,
        );
      },
    );

    test('un fallo al reservar se explica y deja la hora elegida', () async {
      final controller = draft()..addLine(line);
      await settle();
      controller.pickSlot(
        container.read(draftControllerProvider(draftKey)).offer!.slots.first,
      );
      gateway.failure = const BookingFailure(
        BookingFailureReason.centerSuspended,
      );

      await controller.book();

      final state = container.read(draftControllerProvider(draftKey));
      expect(state.failure?.reason, BookingFailureReason.centerSuspended);
      expect(state.slot, isNotNull);
      expect(state.booked, isFalse);
    });
  });
}
