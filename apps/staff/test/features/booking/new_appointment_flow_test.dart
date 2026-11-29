import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_staff/features/booking/domain/model/client_booking.dart';
import 'package:embed_staff/features/booking/domain/model/closed_day.dart';
import 'package:embed_staff/features/booking/domain/model/booking_failure.dart';
import 'package:embed_staff/features/booking/domain/model/booking_professional.dart';
import 'package:embed_staff/features/booking/application/booking_ports.dart';
import 'package:embed_staff/features/booking/domain/model/client_summary.dart';
import 'package:embed_staff/features/booking/domain/model/waitlist_entry.dart';
import 'package:embed_staff/features/booking/presentation/waitlist_screen.dart';
import 'package:embed_staff/features/booking/presentation/widgets/freed_slot_banner.dart';
import 'package:embed_staff/features/booking/presentation/new_appointment_flow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import 'support/booking_fakes.dart';

/// «Nueva cita» de principio a fin, con un servidor de mentira.
void main() {
  setUpAll(loadAppFonts);

  late FakeBookingGateway gateway;
  late int closed;
  late int booked;

  /// Si lo último reservado fue una atención sin cita.
  bool? bookedWalkIn;
  late int waitlisted;

  /// El día que devuelve el selector de fechas la próxima vez que se abra.
  DateTime? pickedDate;

  Future<void> pumpFlow(
    WidgetTester tester, {
    bool canRegister = true,
    ClientSummary? client,
    String? waitlistEntryId,
    bool walkIn = false,
    String? preferredProfessionalId,
    int? preferredMinute,
    void Function(FakeBookingGateway gateway)? setup,
  }) async {
    useTabletScreen(tester);
    gateway = FakeBookingGateway();
    setup?.call(gateway);
    closed = 0;
    booked = 0;
    waitlisted = 0;
    pickedDate = null;
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          bookingGatewayProvider.overrideWithValue(gateway),
          datePickerProvider.overrideWithValue(
            (
              context, {
              required title,
              required initial,
              required first,
            }) async => pickedDate,
          ),
        ],
        child: inApp(
          NewAppointmentFlow(
            day: wednesday,
            today: wednesday,
            canRegister: canRegister,
            client: client,
            waitlistEntryId: waitlistEntryId,
            walkIn: walkIn,
            preferredProfessionalId: preferredProfessionalId,
            preferredMinute: preferredMinute,
            onClose: () => closed++,
            onBooked: ({required walkIn}) {
              booked++;
              bookedWalkIn = walkIn;
            },
            onWaitlisted: () => waitlisted++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Busca a Camila y entra en su cita.
  Future<void> pickCamila(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).first, 'cami');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    // Al buscarla ya se ven sus etiquetas: es a quien se le va a dar la cita.
    expect(find.text('Sensible al dolor'), findsOneWidget);
    await tester.tap(find.text('Camila Paredes Ríos'));
    await tester.pumpAndSettle();
  }

  /// Añade la manicure, que solo hace Marta: con tocarla basta.
  Future<void> addManicure(WidgetTester tester) async {
    await tester.tap(find.text('Añadir servicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manicure semipermanente'));
    await tester.pumpAndSettle();
  }

  testWidgets('con el teclado en pantalla ningún paso se descuadra', (
    tester,
  ) async {
    await pumpFlow(tester);
    // El teclado ocupa casi la mitad de la tablet. Un descuadre haría fallar el test.
    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    // El alta, con sus dos campos; la búsqueda, y la cita con su servicio y su nota.
    await tester.enterText(find.byType(TextField).at(1), 'Rosa Luna');
    await tester.enterText(find.byType(TextField).at(2), '+51 911 222 333');
    await tester.pumpAndSettle();
    await pickCamila(tester);
    await addManicure(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('de buscar a la clienta a reservar, en cinco toques', (
    tester,
  ) async {
    await pumpFlow(tester);
    expect(find.text('miércoles, 18 de noviembre'), findsOneWidget);
    expect(
      find.text('Escribe al menos dos letras para buscar.'),
      findsOneWidget,
    );

    await pickCamila(tester);
    expect(find.text('Camila Paredes Ríos · +51987654321'), findsOneWidget);
    expect(
      find.text('Elige el primer servicio para ver las horas libres.'),
      findsOneWidget,
    );

    await addManicure(tester);
    // Sin preguntar con quién: solo la hace Marta. Y el resumen lo dice.
    expect(find.text('Marta Díaz · 45 min'), findsOneWidget);
    expect(find.text('con Marta Díaz'), findsOneWidget);
    expect(find.textContaining('65.00'), findsWidgets);
    expect(find.text('Elige una hora para reservar.'), findsOneWidget);

    await tester.tap(find.text('11:00'));
    await tester.pump();
    expect(find.text('De 11:00 a 11:45 · 45 min'), findsOneWidget);
    // Con la hora elegida se dice también en qué espacio será.
    expect(find.text('Marta Díaz · 11:00 a 11:45 · Cabina 2'), findsOneWidget);

    await tester.tap(find.text('Reservar cita'));
    await tester.pumpAndSettle();

    expect(booked, 1);
    expect(gateway.booked.single.clientId, 'camila');
    expect(gateway.booked.single.slot.startMinute, 11 * 60);
    expect(gateway.booked.single.lines.single.professional.id, 'marta');
  });

  testWidgets(
    'si la hora se cruza con otra cita suya, se avisa y se puede reservar igualmente',
    (tester) async {
      await pumpFlow(tester);
      // Ese día ya tiene la pedicura con Lucía, de 11:15 a 12:00.
      gateway.clientBookings = const [
        ClientBooking(
          startMinute: 11 * 60 + 15,
          endMinute: 12 * 60,
          professionalIds: ['lucia'],
        ),
      ];
      await pickCamila(tester);
      await addManicure(tester);

      // A las 13:00 no se cruza: nada que decir.
      await tester.tap(find.text('13:00'));
      await tester.pump();
      expect(find.textContaining('Ya tiene cita'), findsNothing);

      // A las 11:00, de 11:00 a 11:45, sí.
      await tester.tap(find.text('11:00'));
      await tester.pump();
      expect(
        find.text(
          'Ya tiene cita de 11:15 a 12:00 con Lucía Fernández ese día. '
          'Si es a propósito, dos servicios a la vez, sigue adelante.',
        ),
        findsOneWidget,
      );

      // No lo impide: manicura y pedicura a la vez, con dos personas, se hace.
      await tester.tap(find.text('Reservar cita'));
      await tester.pumpAndSettle();
      expect(gateway.booked.single.slot.startMinute, 11 * 60);
    },
  );

  testWidgets(
    'abierta desde un rato libre de Lucía, el servicio queda con ella y a esa hora',
    (tester) async {
      await pumpFlow(
        tester,
        preferredProfessionalId: 'lucia',
        preferredMinute: 11 * 60 + 15,
      );
      await pickCamila(tester);
      await tester.tap(find.text('Añadir servicio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Depilación láser'));
      await tester.pumpAndSettle();
      // Lo hacen las dos: elegida la zona, no se pregunta con quién.
      await tester.tap(find.text('Piernas completas'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Lucía Fernández'), findsWidgets);
      expect(find.textContaining('la cita no cabe'), findsNothing);
      // La hora tocada ya está elegida: solo queda reservar.
      await tester.tap(find.text('Reservar cita'));
      await tester.pumpAndSettle();
      expect(booked, 1);
      expect(gateway.booked.single.slot.startMinute, 11 * 60 + 15);
      expect(gateway.booked.single.lines.single.professional.id, 'lucia');
    },
  );

  testWidgets(
    'si a la hora tocada no cabe o quien se quería no hace el servicio, se dice',
    (tester) async {
      const carla = BookingProfessional(id: 'carla', fullName: 'Carla Rojas');
      await pumpFlow(
        tester,
        preferredProfessionalId: 'lucia',
        preferredMinute: 10 * 60,
        setup: (gateway) => gateway
          ..professionals = const [marta, lucia, carla]
          ..laserBy = const {'marta', 'carla'},
      );
      await pickCamila(tester);
      await tester.tap(find.text('Añadir servicio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Depilación láser'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Piernas completas'));
      await tester.pumpAndSettle();

      // Lucía no lo hace: se dice, y se pregunta con quién.
      expect(
        find.text('Lucía Fernández no hace este servicio. Elige con quién.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Carla Rojas'));
      await tester.pumpAndSettle();

      // A las 10:00 no hay hueco: se dice, y no queda ninguna hora elegida.
      expect(
        find.text('A las 10:00 la cita no cabe. Elige otra hora.'),
        findsOneWidget,
      );
      expect(find.text('Elige una hora para reservar.'), findsOneWidget);
    },
  );

  testWidgets(
    'una clienta nueva con un teléfono que ya existe usa la ficha que hay',
    (tester) async {
      await pumpFlow(tester);

      await tester.enterText(find.byType(TextField).at(1), 'Camila Paredes');
      await tester.enterText(find.byType(TextField).at(2), '987 654 321');
      await tester.tap(find.text('Dar de alta y continuar'));
      await tester.pumpAndSettle();
      // Aquí no se sabe de qué país es el centro: sin prefijo no vale.
      expect(find.textContaining('No parece un teléfono'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(2), '+51 987 654 321');
      await tester.tap(find.text('Dar de alta y continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Ya hay una clienta con ese teléfono.'), findsOneWidget);
      expect(gateway.registered, isEmpty);

      await tester.tap(find.text('Usar esa ficha'));
      await tester.pumpAndSettle();

      expect(find.text('Camila Paredes Ríos · +51987654321'), findsOneWidget);
      expect(gateway.registered, isEmpty);
    },
  );

  testWidgets(
    'quien no existe se da de alta sin escribir su nombre dos veces',
    (tester) async {
      await pumpFlow(tester);

      await tester.enterText(find.byType(TextField).first, 'Rosa Luna');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No hay ninguna clienta con «Rosa Luna»'),
        findsOneWidget,
      );

      // El nombre ya está en el alta: solo falta el teléfono.
      await tester.enterText(find.byType(TextField).at(2), '+51 911 222 333');
      await tester.tap(find.text('Dar de alta y continuar'));
      await tester.pumpAndSettle();

      expect(gateway.registered.single.fullName, 'Rosa Luna');
      expect(find.text('Rosa Luna · +51911222333'), findsOneWidget);
    },
  );

  testWidgets('un servicio con variantes pregunta cuál y con quién', (
    tester,
  ) async {
    await pumpFlow(tester);
    await pickCamila(tester);

    await tester.tap(find.text('Añadir servicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Depilación láser'));
    await tester.pumpAndSettle();
    expect(find.text('¿CUÁL?'), findsOneWidget);
    expect(find.text('¿CON QUIÉN?'), findsOneWidget);

    await tester.tap(find.text('Piernas completas'));
    await tester.pump();
    await tester.tap(find.text('Lucía Fernández'));
    await tester.pumpAndSettle();

    expect(find.text('Depilación láser · Piernas completas'), findsOneWidget);
    expect(find.text('Lucía Fernández · 45 min'), findsOneWidget);
    expect(find.text('Añadir otro servicio'), findsOneWidget);
  });

  testWidgets(
    'si otra tablet ocupa la hora, propone las más cercanas y se reserva con un toque',
    (tester) async {
      await pumpFlow(tester);
      await pickCamila(tester);
      await addManicure(tester);
      await tester.tap(find.text('11:00'));
      await tester.pump();
      // Mientras se decide, otra tablet se lleva las 11:00.
      gateway.freeMinutes = [9 * 60, 11 * 60 + 15, 13 * 60, 15 * 60 + 30];

      await tester.tap(find.text('Reservar cita'));
      await tester.pumpAndSettle();

      expect(booked, 0);
      expect(find.text('Ese hueco ya no está libre'), findsOneWidget);
      expect(find.text('Reservar aquí'), findsNWidgets(4));

      // La primera propuesta es la más cercana: las 11:15.
      await tester.tap(find.text('Reservar aquí').first);
      await tester.pumpAndSettle();

      expect(booked, 1);
      expect(gateway.booked.single.slot.startMinute, 11 * 60 + 15);
    },
  );

  testWidgets(
    'una profesional con permiso de agenda reserva, pero no da de alta',
    (tester) async {
      await pumpFlow(tester, canRegister: false);
      expect(find.text('¿Es su primera vez?'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'Rosa Luna');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pide a recepción'), findsOneWidget);

      await pickCamila(tester);
      expect(find.text('Camila Paredes Ríos · +51987654321'), findsOneWidget);
    },
  );

  testWidgets('si ese día no cabe, se la apunta en la lista de espera', (
    tester,
  ) async {
    await pumpFlow(tester);
    gateway.freeMinutes = [];
    await pickCamila(tester);
    await addManicure(tester);
    expect(find.textContaining('Ese día la cita no cabe'), findsOneWidget);
    expect(find.text('¿Le vale otro día cercano?'), findsOneWidget);
    // Para qué queda apuntada ya se sabe: lo que se estaba reservando.
    expect(
      find.textContaining('«Manicure semipermanente» con Marta Díaz'),
      findsOneWidget,
    );
    expect(find.text('Desde: mié, 18 nov 2026'), findsOneWidget);
    expect(find.text('Hasta: mié, 25 nov 2026'), findsOneWidget);

    // El último día se puede alargar.
    pickedDate = DateTime(2026, 11, 30);
    await tester.tap(find.text('Hasta: mié, 25 nov 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Hasta: lun, 30 nov 2026'), findsOneWidget);

    await tester.tap(find.text('Apuntar en la lista de espera'));
    await tester.pumpAndSettle();
    expect(waitlisted, 1);
    expect(booked, 0);
    final entry = gateway.waitlisted.single;
    expect(entry.clientId, 'camila');
    expect(entry.line.service.id, manicure.id);
    expect(entry.line.professional.id, 'marta');
    expect(entry.from, wednesday);
    expect(entry.to, DateTime(2026, 11, 30));
    expect(entry.notes, isNull);
  });

  testWidgets(
    'con el teclado en pantalla, el alta rápida cabe entera: su botón no queda a medias',
    (tester) async {
      await pumpFlow(tester);
      // El teclado de la tablet se lleva unos 330 de los 800 de alto.
      tester.view.physicalSize = const Size(1280, 470);
      await tester.pumpAndSettle();

      expect(
        find
            .widgetWithText(FilledButton, 'Dar de alta y continuar')
            .hitTestable(at: const Alignment(0, 0.9)),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'si ese día el centro no abre, se dice por qué y no se ofrece esperar',
    (tester) async {
      await pumpFlow(tester);
      gateway.closed = const ClosedDay(holiday: false, occasion: 'Inventario');
      await pickCamila(tester);
      await addManicure(tester);

      expect(
        find.text('El centro cierra ese día: Inventario. Prueba otro día.'),
        findsOneWidget,
      );
      expect(find.textContaining('Ese día la cita no cabe'), findsNothing);
      expect(find.text('Apuntar en la lista de espera'), findsNothing);
    },
  );

  testWidgets(
    'desde la lista de espera se va derecho a reservar, y al reservar sale de ella',
    (tester) async {
      await pumpFlow(tester, client: camila, waitlistEntryId: 'w1');
      // Sin paso de elegir clienta.
      expect(find.text('Camila Paredes Ríos · +51987654321'), findsOneWidget);
      await addManicure(tester);
      await tester.tap(find.text('11:00'));
      await tester.pump();
      await tester.tap(find.text('Reservar cita'));
      await tester.pumpAndSettle();
      expect(booked, 1);
      expect(gateway.waitlistBooked, [('w1', 'cita1')]);
    },
  );

  testWidgets('quien viene de la lista de espera no se vuelve a apuntar', (
    tester,
  ) async {
    await pumpFlow(tester, client: camila, waitlistEntryId: 'w1');
    gateway.freeMinutes = [];
    await addManicure(tester);
    expect(find.textContaining('Ese día la cita no cabe'), findsOneWidget);
    expect(find.text('Apuntar en la lista de espera'), findsNothing);
  });

  group('la lista de espera', () {
    final picked = <WaitlistEntry>[];
    var closedList = 0;

    Future<void> pumpWaitlist(
      WidgetTester tester, {
      FittingSlot? fitting,
    }) async {
      useTabletScreen(tester);
      gateway = FakeBookingGateway()
        ..waiting = [
          WaitlistEntry(
            id: 'w1',
            client: camila,
            serviceName: 'Manicura',
            professionalName: 'Marta Díaz',
            from: DateTime(2026, 11, 21),
            to: DateTime(2026, 11, 28),
            notes: 'mejor por la tarde',
          ),
          WaitlistEntry(
            id: 'w2',
            client: camila,
            serviceName: null,
            professionalName: null,
            from: DateTime(2026, 11, 27),
            to: DateTime(2026, 11, 27),
            notes: null,
          ),
          // Le valía hasta antes de hoy.
          WaitlistEntry(
            id: 'w3',
            client: camila,
            serviceName: 'Pedicura',
            professionalName: null,
            from: DateTime(2026, 11, 10),
            to: DateTime(2026, 11, 17),
            notes: null,
          ),
        ];
      picked.clear();
      closedList = 0;
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [bookingGatewayProvider.overrideWithValue(gateway)],
          child: inApp(
            Material(
              child: WaitlistScreen(
                today: wednesday,
                fitting: fitting,
                onClose: () => closedList++,
                onBook: picked.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('dice quién espera, para qué y entre qué días', (tester) async {
      await pumpWaitlist(tester);
      expect(
        find.text('2 esperando · la que lleva más tiempo, primero'),
        findsOneWidget,
      );
      expect(find.text('Manicura · con Marta Díaz'), findsOneWidget);
      expect(
        find.text(
          'Le vale del 21 nov 2026 al 28 nov 2026 · Nota: mejor por la tarde',
        ),
        findsOneWidget,
      );
      // Un servicio que ya no se ofrece, con quien sea, un solo día.
      expect(
        find.text('Un servicio que ya no se ofrece · con quien sea'),
        findsOneWidget,
      );
      expect(find.text('Le vale el 27 nov 2026'), findsOneWidget);
    });

    testWidgets(
      'la que ya pasó su fecha queda aparte, plegada, y se puede reservar o quitar',
      (tester) async {
        await pumpWaitlist(tester);
        // No cuenta entre las que esperan, y no se ve hasta desplegarla.
        expect(
          find.text('2 esperando · la que lleva más tiempo, primero'),
          findsOneWidget,
        );
        expect(find.text('Pedicura · con quien sea'), findsNothing);

        await tester.tap(
          find.text('1 ya pasó su fecha: llámala por si aún la quiere'),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pedicura · con quien sea'), findsOneWidget);
        expect(
          find.text('Le vale del 10 nov 2026 al 17 nov 2026'),
          findsOneWidget,
        );

        await tester.tap(
          find.widgetWithText(FilledButton, 'Reservar cita').last,
        );
        expect(picked.single.id, 'w3');
      },
    );

    testWidgets('con un hueco liberado no salen las que ya pasaron su fecha', (
      tester,
    ) async {
      await pumpWaitlist(
        tester,
        fitting: (when: 'jueves 26, 11:00', ids: {'w1'}),
      );
      expect(find.textContaining('ya pasó su fecha'), findsNothing);
    });

    testWidgets('reservar abre la reserva de esa clienta', (tester) async {
      await pumpWaitlist(tester);
      await tester.tap(
        find.widgetWithText(FilledButton, 'Reservar cita').first,
      );
      await tester.pumpAndSettle();
      expect(picked.single.id, 'w1');
    });

    testWidgets('quitar de la lista se confirma', (tester) async {
      await pumpWaitlist(tester);
      await tester.tap(
        find.widgetWithText(TextButton, 'Quitar de la lista').first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Deja de esperar'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
      await tester.pumpAndSettle();
      expect(gateway.stopped, isEmpty);

      await tester.tap(
        find.widgetWithText(TextButton, 'Quitar de la lista').first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Quitar de la lista'),
      );
      await tester.pumpAndSettle();
      expect(gateway.stopped, ['w1']);
      expect(
        find.text('1 esperando · la que lleva más tiempo, primero'),
        findsOneWidget,
      );
    });

    testWidgets('con un hueco liberado salen solo quienes encajan en él', (
      tester,
    ) async {
      await pumpWaitlist(
        tester,
        fitting: (when: 'lun, 23 nov a las 10:00', ids: {'w2'}),
      );
      expect(
        find.text('Encajan en el hueco del lun, 23 nov a las 10:00.'),
        findsOneWidget,
      );
      expect(
        find.text('1 esperando · la que lleva más tiempo, primero'),
        findsOneWidget,
      );
      expect(find.text('Manicura · con Marta Díaz'), findsNothing);
      expect(find.text('Le vale el 27 nov 2026'), findsOneWidget);

      // Se puede ver la lista entera.
      await tester.tap(find.widgetWithText(TextButton, 'Ver toda la lista'));
      await tester.pumpAndSettle();
      expect(find.text('Manicura · con Marta Díaz'), findsOneWidget);
      expect(find.textContaining('Encajan en el hueco'), findsNothing);
    });

    testWidgets('si quien encajaba ya no espera, se dice', (tester) async {
      await pumpWaitlist(
        tester,
        fitting: (when: 'lun, 23 nov a las 10:00', ids: {'ya-no'}),
      );
      expect(
        find.text('Ya no queda nadie esperando que encaje en ese hueco.'),
        findsOneWidget,
      );
    });

    testWidgets('el aviso del hueco liberado dice cuántas encajan', (
      tester,
    ) async {
      var seen = 0;
      var dismissed = 0;
      Future<void> pumpBanner(int fitting) => tester.pumpWidget(
        inApp(
          Material(
            child: FreedSlotBanner(
              when: 'lun, 23 nov a las 10:00',
              fitting: fitting,
              onSee: () => seen++,
              onDismiss: () => dismissed++,
            ),
          ),
        ),
      );
      useTabletScreen(tester);
      await pumpBanner(1);
      expect(
        find.text(
          'Se ha liberado un hueco el lun, 23 nov a las 10:00. 1 de la lista de '
          'espera encaja en él.',
        ),
        findsOneWidget,
      );
      await pumpBanner(3);
      expect(
        find.textContaining('3 de la lista de espera encajan en él.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Ver quién encaja'));
      await tester.tap(find.byTooltip('Cerrar el aviso'));
      expect((seen, dismissed), (1, 1));
    });

    testWidgets('sin nadie esperando lo dice', (tester) async {
      await pumpWaitlist(tester);
      gateway.waiting = [];
      await tester.tap(find.byTooltip('Cerrar la lista de espera'));
      expect(closedList, 1);
    });
  });

  group('atender ahora', () {
    testWidgets('alguien de paso: lo que no pide ficha, y ya', (tester) async {
      await pumpFlow(tester, walkIn: true);
      expect(find.text('Atender ahora'), findsOneWidget);
      expect(find.text('PASO 1 DE 2 · ¿A QUIÉN SE ATIENDE?'), findsOneWidget);
      await tester.tap(find.text('Seguir sin ficha'));
      await tester.pumpAndSettle();
      expect(find.text('De paso, sin ficha'), findsOneWidget);

      // El láser pide ficha: se ve, pero no se puede elegir.
      await tester.tap(find.text('Añadir servicio'));
      await tester.pumpAndSettle();
      expect(find.text('Pide ficha'), findsOneWidget);
      await tester.tap(find.text('Depilación láser'));
      await tester.pumpAndSettle();
      expect(find.text('Pide ficha'), findsOneWidget);
      await tester.tap(find.text('Manicure semipermanente'));
      await tester.pumpAndSettle();

      // Cabe ahora: ya está elegido, sin elegir día y sin ofrecer repetirla.
      expect(find.text('HOY'), findsOneWidget);
      expect(find.text('Ahora · 10:07'), findsOneWidget);
      expect(find.text('Ahora'), findsOneWidget);
      expect(find.text('De 10:07 a 10:52 · 45 min'), findsOneWidget);
      expect(find.text('Repetir la cita'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Atender ahora'));
      await tester.pumpAndSettle();
      expect(gateway.attended.single.clientId, isNull);
      expect(gateway.attended.single.slot.startMinute, 10 * 60 + 7);
      expect(booked, 1);
    });

    testWidgets(
      'con ficha puede ser cualquier servicio, y esperar a una hora',
      (tester) async {
        await pumpFlow(
          tester,
          walkIn: true,
          setup: (gateway) => gateway.nowMinute = null,
        );
        await pickCamila(tester);
        await addManicure(tester);
        expect(
          find.text(
            'Ahora mismo no cabe. Puede esperar a una de estas horas, como mucho 30 minutos.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Ahora ·'), findsNothing);
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Atender ahora'),
              )
              .onPressed,
          isNull,
        );
        // Puede esperar un poco, o preferir venir más tarde.
        expect(find.text('Darle cita para más tarde'), findsOneWidget);
        await tester.tap(find.text('11:00'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(FilledButton, 'Atender a las 11:00'),
        );
        await tester.pumpAndSettle();
        expect(gateway.attended.single.clientId, 'camila');
        expect(gateway.attended.single.slot.startMinute, 11 * 60);
        expect(bookedWalkIn, isTrue);
      },
    );

    testWidgets(
      'si no cabe pronto, se le da cita para más tarde sin volver a elegir nada',
      (tester) async {
        final free = <int>[];
        await pumpFlow(
          tester,
          walkIn: true,
          setup: (gateway) {
            free.addAll(gateway.freeMinutes);
            gateway
              ..nowMinute = null
              ..freeMinutes = [];
          },
        );
        await pickCamila(tester);
        await addManicure(tester);
        await tester.enterText(
          find.widgetWithText(TextField, 'Nota para la cita'),
          'Prefiere por la tarde',
        );
        expect(
          find.text('No cabe ni ahora ni en los próximos 30 minutos.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Darle cita para más tarde'));
        await tester.pumpAndSettle();

        // Ya es una cita: con su día, su lista de espera y lo que se traía.
        expect(find.text('Nueva cita'), findsOneWidget);
        expect(find.text('Atender ahora'), findsNothing);
        expect(find.text('Manicure semipermanente'), findsWidgets);
        expect(find.text('Prefiere por la tarde'), findsOneWidget);
        expect(find.text('Apuntar en la lista de espera'), findsOneWidget);

        // Al día siguiente sí hay hora, y se reserva como cualquier cita.
        gateway.freeMinutes = free;
        await tester.tap(find.byTooltip('Día siguiente'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('11:00'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reservar cita'));
        await tester.pumpAndSettle();

        expect(gateway.attended, isEmpty);
        expect(gateway.booked.single.clientId, 'camila');
        expect(
          gateway.booked.single.lines.single.service.name,
          'Manicure semipermanente',
        );
        expect(bookedWalkIn, isFalse);
      },
    );

    testWidgets('a alguien de paso no se le da cita: se dice que pide ficha', (
      tester,
    ) async {
      await pumpFlow(
        tester,
        walkIn: true,
        setup: (gateway) => gateway
          ..nowMinute = null
          ..freeMinutes = [],
      );
      await tester.tap(find.text('Seguir sin ficha'));
      await tester.pumpAndSettle();
      await addManicure(tester);
      expect(
        find.text('No cabe ni ahora ni en los próximos 30 minutos.'),
        findsOneWidget,
      );
      expect(find.text('Darle cita para más tarde'), findsNothing);
      expect(
        find.text('Para darle cita más tarde hace falta su ficha.'),
        findsOneWidget,
      );
    });

    testWidgets('si no cabe pronto, se dice y no se apunta a esperar', (
      tester,
    ) async {
      await pumpFlow(
        tester,
        walkIn: true,
        setup: (gateway) => gateway
          ..nowMinute = null
          ..freeMinutes = [],
      );
      await pickCamila(tester);
      await addManicure(tester);
      expect(
        find.text('No cabe ni ahora ni en los próximos 30 minutos.'),
        findsOneWidget,
      );
      expect(find.text('Apuntar en la lista de espera'), findsNothing);
    });

    testWidgets(
      'si se tarda demasiado y la hora ya no es «ahora», se dice y se buscan de nuevo',
      (tester) async {
        await pumpFlow(tester, walkIn: true);
        await pickCamila(tester);
        await addManicure(tester);
        final searches = gateway.searchedDays.length;
        gateway.failure = const BookingFailure(
          BookingFailureReason.walkInNoLongerNow,
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Atender ahora'));
        await tester.pumpAndSettle();

        expect(gateway.attended, isEmpty);
        expect(
          find.text(
            'Ha pasado demasiado rato y esa hora ya no es «ahora». Elige otra.',
          ),
          findsOneWidget,
        );
        expect(gateway.searchedDays.length, searches + 1);
        expect(booked, 0);
      },
    );

    testWidgets('en una cita normal no se sigue sin ficha', (tester) async {
      await pumpFlow(tester);
      expect(find.text('Seguir sin ficha'), findsNothing);
    });
  });

  group('una cita que se repite', () {
    Future<void> prepare(WidgetTester tester) async {
      await pickCamila(tester);
      await addManicure(tester);
      await tester.tap(find.text('11:00'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(Switch));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
    }

    testWidgets('se dice cada cuánto y cuántas, y hasta cuándo llega', (
      tester,
    ) async {
      await pumpFlow(tester);
      await prepare(tester);
      // De entrada, seis sesiones, una cada cuatro semanas.
      expect(
        find.text(
          'Cada 4 semanas, a la misma hora, hasta el miércoles, 7 de abril de '
          '2027.',
        ),
        findsOneWidget,
      );
      expect(find.text('Reservar 6 citas'), findsOneWidget);

      await tester.tap(find.byTooltip('Menos: Cada cuántas semanas'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Menos: Cuántas citas en total'));
      await tester.pumpAndSettle();
      expect(find.text('Reservar 5 citas'), findsOneWidget);
      expect(
        find.textContaining('Cada 3 semanas, a la misma hora, hasta el'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reservar 5 citas'));
      await tester.pumpAndSettle();
      expect(gateway.series.single.repeat.everyWeeks, 3);
      expect(gateway.series.single.repeat.occurrences, 5);
      expect(gateway.booked, isEmpty);
      // Todas cabían: se dice, y se cierra al darle a «Listo».
      expect(find.text('Reservadas las 5 citas'), findsOneWidget);
      expect(find.text('Reservada'), findsNWidgets(5));
      expect(booked, 0);
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(booked, 1);
    });

    testWidgets('las que no caben se dicen, para reservarlas aparte', (
      tester,
    ) async {
      await pumpFlow(
        tester,
        setup: (gateway) => gateway.seriesSkipped = {2, 4},
      );
      await prepare(tester);
      await tester.tap(find.text('Reservar 6 citas'));
      await tester.pumpAndSettle();
      expect(find.text('Reservadas 4 de 6 citas'), findsOneWidget);
      expect(
        find.text('2 no cabían. Resérvalas aparte, otro día o a otra hora.'),
        findsOneWidget,
      );
      // Cada una lleva su etiqueta y, debajo, el motivo.
      expect(find.text('No reservada'), findsNWidgets(2));
      expect(find.text('Esa hora no está libre'), findsNWidgets(2));
      expect(
        find.text('miércoles, 13 de enero de 2027 · 11:00'),
        findsOneWidget,
      );
    });

    testWidgets('apagado, se reserva una sola cita', (tester) async {
      await pumpFlow(tester);
      await prepare(tester);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reservar cita'));
      await tester.pumpAndSettle();
      expect(gateway.series, isEmpty);
      expect(gateway.booked, hasLength(1));
      expect(booked, 1);
    });
  });

  testWidgets('se puede salir sin reservar', (tester) async {
    await pumpFlow(tester);

    await tester.tap(find.byTooltip('Cerrar sin reservar'));

    expect(closed, 1);
    expect(gateway.booked, isEmpty);
  });
}
