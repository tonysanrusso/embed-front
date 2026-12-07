import 'package:embed_staff/features/agenda/domain/model/earlier_note.dart';
import 'package:embed_staff/features/agenda/application/agenda_controller.dart';
import 'package:embed_staff/features/agenda/application/agenda_ports.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_viewer.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_service.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/my_day.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_action.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_flow.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_step.dart';
import 'package:embed_staff/features/agenda/presentation/my_day_screen.dart';
import 'package:embed_staff/features/agenda/presentation/session_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embed_shared/api/no_retry.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';
import 'support/agenda_fakes.dart';

/// «Mi día»: qué le toca a una profesional con cada servicio suyo, y su pantalla con un
/// servidor de mentira. Carla tiene a las 10:00 la limpieza facial de Ana.
void main() {
  setUpAll(loadAppFonts);

  const carla = AgendaViewer(
    employeeId: 'carla',
    frontDesk: false,
    clinicalPermission: true,
  );

  /// Carla si además llevara el mostrador: recepción y caja, o administra.
  const carlaAtDesk = AgendaViewer(
    employeeId: 'carla',
    frontDesk: true,
    clinicalPermission: true,
  );

  VisitStep step(
    VisitStepKind kind, {
    String? lineId,
    VisitStepStatus status = VisitStepStatus.pending,
  }) => VisitStep(
    id: kind.name,
    lineId: lineId,
    kind: kind,
    actor: VisitStepActor.professional,
    status: status,
  );
  final questionnaire = step(VisitStepKind.healthQuestionnaire);
  final notes = step(VisitStepKind.sessionNotes, lineId: 'linea-ana');
  final photosAfter = step(VisitStepKind.photosAfter, lineId: 'linea-ana');

  group('qué le toca con cada servicio', () {
    /// El día de [viewer] con la cita de Ana en ese punto.
    Future<MyDay> dayWith(
      VisitStatus visit,
      LineStatus line, {
      List<VisitStep> steps = const [],
      AgendaViewer viewer = carla,
    }) async {
      final gateway = FakeAgendaGateway()
        ..anaVisit = visit
        ..anaLine = line
        ..anaSteps = steps;
      return MyDay.of(
        day: await gateway.loadDay(wednesday),
        flows: await gateway.myFlows(wednesday),
        viewer: viewer,
      );
    }

    test('solo salen sus servicios, no los de otra profesional', () async {
      final day = await dayWith(VisitStatus.confirmed, LineStatus.pending);

      expect(day.services.single.service.lineId, 'linea-ana');
      expect(day.services.single.moment, MyServiceMoment.expected);
      expect(day.now, isNull);
      // Sin nada entre manos, lo siguiente es la que falta por llegar.
      expect(day.next, same(day.services.single));
      expect(day.performed, 0);
      expect(day.toWrite, isEmpty);
    });

    test('la clienta ha llegado y le falta algo: sigue en recepción', () async {
      final day = await dayWith(
        VisitStatus.arrived,
        LineStatus.pending,
        steps: [questionnaire, notes],
      );

      expect(day.services.single.moment, MyServiceMoment.inReception);
      expect(day.now, isNull);
    });

    test('con todo hecho antes de cabina, está lista para pasar', () async {
      final day = await dayWith(
        VisitStatus.arrived,
        LineStatus.pending,
        steps: [
          step(VisitStepKind.healthQuestionnaire, status: VisitStepStatus.done),
          notes,
        ],
      );

      expect(day.services.single.moment, MyServiceMoment.ready);
      expect(day.now?.service.lineId, 'linea-ana');
      // Con algo que le toca ahora, no hay «a continuación».
      expect(day.next, isNull);
    });

    test('lo que tiene en marcha es lo que le toca ahora', () async {
      final day = await dayWith(
        VisitStatus.inProgress,
        LineStatus.inProgress,
        steps: [notes],
      );

      expect(day.now?.moment, MyServiceMoment.inProgress);
    });

    test('finalizado sin sus notas, queda por escribir', () async {
      final day = await dayWith(
        VisitStatus.completed,
        LineStatus.completed,
        steps: [notes, photosAfter],
      );

      expect(day.services.single.moment, MyServiceMoment.toWrite);
      expect(day.toWrite.single.notesPending, isTrue);
      expect(day.now, isNull);
      // Ya está hecho, aunque le falte escribir; y no queda nada por delante.
      expect(day.performed, 1);
      expect(day.next, isNull);
    });

    test('con las notas hechas y sin las fotos, quedan las fotos', () async {
      final day = await dayWith(
        VisitStatus.completed,
        LineStatus.completed,
        steps: [
          step(
            VisitStepKind.sessionNotes,
            lineId: 'linea-ana',
            status: VisitStepStatus.done,
          ),
          photosAfter,
        ],
      );

      expect(day.toWrite.single.notesPending, isFalse);
    });

    test('quien no escribe en la ficha no tiene nada por escribir', () async {
      final day = await dayWith(
        VisitStatus.completed,
        LineStatus.completed,
        steps: [notes],
        viewer: const AgendaViewer(
          employeeId: 'carla',
          frontDesk: false,
          clinicalPermission: false,
        ),
      );

      expect(day.services.single.moment, MyServiceMoment.done);
      expect(day.toWrite, isEmpty);
    });

    test(
      'terminado y sin pagar: «por cobrar» solo para quien lleva la caja',
      () async {
        // A quien solo atiende no se le dice: no es ella quien cobra.
        final hers = await dayWith(VisitStatus.completed, LineStatus.completed);
        expect(hers.services.single.moment, MyServiceMoment.done);

        final atDesk = await dayWith(
          VisitStatus.completed,
          LineStatus.completed,
          steps: [notes],
          viewer: carlaAtDesk,
        );
        // Que se vaya sin pagar corre más prisa que las notas, que siguen pendientes.
        expect(atDesk.services.single.moment, MyServiceMoment.toCharge);
        expect(atDesk.toWrite.single.notesPending, isTrue);
        expect(atDesk.performed, 1);
      },
    );

    test('lo que va con retraso: quien no llega y lo que se alarga', () async {
      // La cita de Ana es de 10:00 a 11:00.
      final expected = (await dayWith(
        VisitStatus.confirmed,
        LineStatus.pending,
      )).services.single;
      // Dentro del margen no se dice nada: unos minutos no son un retraso.
      expect(expected.delayAt(10 * 60 + 5), isNull);
      expect(expected.delayAt(10 * 60 + 25), (
        kind: MyDelayKind.late,
        minutes: 25,
      ));

      final running = (await dayWith(
        VisitStatus.inProgress,
        LineStatus.inProgress,
      )).services.single;
      // En curso y en hora, nada; pasada su hora de acabar, se alarga.
      expect(running.delayAt(10 * 60 + 50), isNull);
      expect(running.delayAt(11 * 60 + 15), (
        kind: MyDelayKind.overrun,
        minutes: 15,
      ));

      // Quien ya ha llegado y espera no «llega tarde».
      final arrived = (await dayWith(
        VisitStatus.arrived,
        LineStatus.pending,
      )).services.single;
      expect(arrived.delayAt(10 * 60 + 40), isNull);
    });

    test('quién marca la llegada y quién cobra, perfil a perfil', () async {
      final day = await FakeAgendaGateway().loadDay(wednesday);
      final hers = day.appointment(FakeAgendaGateway.anaId)!;
      final martas = day.appointment('cita-paso')!;
      const onlyAttends = carla;
      const charges = AgendaViewer(
        employeeId: 'carla',
        frontDesk: false,
        clinicalPermission: true,
        charges: true,
      );

      // Quien solo atiende recibe a las suyas; no cobra.
      expect(onlyAttends.mayReceive(hers), isTrue);
      expect(onlyAttends.mayReceive(martas), isFalse);
      expect(onlyAttends.mayCharge(hers), isFalse);
      // Con el permiso de cobrar, las suyas; las de otra profesional, no.
      expect(charges.mayCharge(hers), isTrue);
      expect(charges.mayCharge(martas), isFalse);
      // Quien lleva el mostrador, todas.
      expect(carlaAtDesk.mayReceive(martas), isTrue);
      expect(carlaAtDesk.mayCharge(martas), isTrue);
    });

    test('lo que queda por pagar descuenta el adelanto ya pagado', () {
      AgendaAppointment paying(PaymentStatus payment) => AgendaAppointment(
        id: 'una',
        visit: VisitStatus.completed,
        payment: payment,
        span: const MinuteSpan(600, 660),
        currency: 'PEN',
        total: 90,
        deposit: 30,
        services: const [
          AppointmentService(
            lineId: 'linea',
            serviceId: 'limpieza',
            serviceName: 'Limpieza facial',
            professionalId: 'carla',
            professionalName: 'Carla Rojas',
            startMinute: 600,
            price: 90,
            status: LineStatus.completed,
            requiresConsent: false,
          ),
        ],
      );

      expect(paying(PaymentStatus.unpaid).due, 90);
      expect(paying(PaymentStatus.depositPaid).due, 60);
      expect(paying(PaymentStatus.depositPaid).toCharge, isTrue);
      expect(paying(PaymentStatus.paid).toCharge, isFalse);
    });

    test('la retiene lo de la visita y su consentimiento, no el de otro', () {
      final other = VisitFlow(
        steps: [step(VisitStepKind.consent, lineId: 'otra')],
        consentSigned: const {},
      );
      expect(other.holdsBack('linea-ana'), isFalse);
      expect(other.holdsBack('otra'), isTrue);

      final visit = VisitFlow(steps: [questionnaire], consentSigned: const {});
      expect(visit.holdsBack('linea-ana'), isTrue);
      // Las notas y las fotos son de la sesión: no la retienen en recepción.
      final session = VisitFlow(
        steps: [notes, photosAfter],
        consentSigned: const {},
      );
      expect(session.holdsBack('linea-ana'), isFalse);
    });
  });

  group('la pantalla', () {
    late FakeAgendaGateway gateway;

    Future<void> pumpMyDay(
      WidgetTester tester, {
      AgendaViewer viewer = carla,
      bool writes = true,
      VoidCallback? onNewAppointment,
      VoidCallback? onAttendNow,
      ValueChanged<AgendaAppointment>? onCharge,
      void Function(SessionTask task, AppointmentService service)? onSession,
      VoidCallback? onSchedule,
      required void Function(FakeAgendaGateway gateway) setup,
    }) async {
      useTabletScreen(tester);
      gateway = FakeAgendaGateway();
      setup(gateway);
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [
            agendaGatewayProvider.overrideWithValue(gateway),
            offlineOutboxProvider.overrideWithValue(FakeOfflineOutbox()),
          ],
          child: inApp(
            MyDayScreen(
              active: true,
              viewer: viewer,
              writes: writes,
              onNewAppointment: onNewAppointment,
              onAttendNow: onAttendNow,
              // La caja la pone el marco: aquí, algo que diga lo que se le pasa.
              cash: viewer.frontDesk
                  ? ({required dayOver}) =>
                        Text(dayOver ? 'caja: día hecho' : 'caja: en marcha')
                  : null,
              onMoveAppointment: null,
              onHandOver: (_) {},
              onCompleteData: (_) {},
              onCharge: onCharge,
              onDepositLeft: null,
              onSession: (task, _, service) => onSession?.call(task, service),
              onSchedule: onSchedule ?? () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('desde su día llega a su horario, también con el día vacío', (
      tester,
    ) async {
      var asked = 0;
      await pumpMyDay(tester, onSchedule: () => asked++, setup: (_) {});
      await tester.tap(find.text('Mi horario'));
      expect(asked, 1);
    });

    testWidgets('enseña su día y destaca a la clienta lista para pasar', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        setup: (gateway) => gateway
          ..anaVisit = VisitStatus.arrived
          ..anaSteps = [notes],
      );

      expect(find.text('Mi día'), findsOneWidget);
      expect(
        find.text('miércoles, 18 de noviembre · 1 servicio'),
        findsOneWidget,
      );
      // Arriba, lo que le toca; abajo, el día entero. La cita de Marta no es suya.
      expect(find.text('Puede pasar'), findsNWidgets(2));
      expect(find.text('Ana Torres'), findsNWidgets(2));
      expect(find.text('Diseño de cejas'), findsNothing);
      expect(find.text('Todo al día.'), findsOneWidget);
      // Le toca ahora: no es «a continuación». Y cómo lleva el día.
      expect(find.text('A CONTINUACIÓN'), findsNothing);
      expect(find.text('0 de 1 hechos'), findsOneWidget);
      // Solo atiende: ni reserva, ni recibe, ni lleva la caja.
      expect(find.text('Atender ahora'), findsNothing);
      expect(find.text('Nueva cita'), findsNothing);
      expect(find.text('POR COBRAR'), findsNothing);
      expect(find.textContaining('caja:'), findsNothing);

      // «Abrir la cita» lleva al mismo detalle que la agenda, y desde ahí se inicia.
      await tester.tap(find.text('Abrir la cita'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Iniciar · Limpieza facial'));
      await tester.pumpAndSettle();

      expect(gateway.serviceActions.single.kind, 'start');
      expect(find.text('En curso'), findsWidgets);
    });

    testWidgets('lo que dejó por escribir se abre desde el lateral', (
      tester,
    ) async {
      final asked = <SessionTask>[];
      await pumpMyDay(
        tester,
        onSession: (task, service) {
          expect(service.lineId, 'linea-ana');
          asked.add(task);
        },
        setup: (gateway) => gateway
          ..anaVisit = VisitStatus.completed
          ..anaLine = LineStatus.completed
          ..anaSteps = [notes],
      );

      expect(find.text('Faltan las notas'), findsOneWidget);
      expect(find.text('Todo al día.'), findsNothing);
      await tester.tap(find.text('Escribir las notas'));

      expect(asked, [SessionTask.close]);
    });

    testWidgets(
      'las notas de días anteriores siguen a la vista y se abren desde ahí',
      (tester) async {
        final asked = <String>[];
        await pumpMyDay(
          tester,
          onSession: (task, service) {
            expect(task, SessionTask.close);
            asked.add(service.lineId);
          },
          setup: (gateway) => gateway.earlier = [
            // Ayer, y otra de la semana pasada, de alguien de paso.
            EarlierNote(
              appointmentId: FakeAgendaGateway.anaId,
              lineId: 'linea-ana',
              day: DateTime.utc(2026, 11, 17),
              serviceName: 'Limpieza facial profunda',
              clientName: 'Ana Torres',
            ),
            EarlierNote(
              appointmentId: 'otra',
              lineId: 'linea-otra',
              day: DateTime.utc(2026, 11, 11),
              serviceName: 'Peeling químico',
            ),
          ],
        );

        expect(find.text('DE DÍAS ANTERIORES'), findsOneWidget);
        expect(find.text('Ayer · Limpieza facial profunda'), findsOneWidget);
        expect(find.text('mié, 11 nov · Peeling químico'), findsOneWidget);
        expect(find.text('Clienta de paso'), findsOneWidget);
        expect(find.text('Todo al día.'), findsNothing);

        // Se abre con la cita de aquel día, que se trae entonces.
        gateway.loadedDays.clear();
        await tester.tap(find.text('Escribir las notas').first);
        await tester.pumpAndSettle();
        expect(gateway.loadedDays, [DateTime.utc(2026, 11, 17)]);
        expect(asked, ['linea-ana']);
      },
    );

    testWidgets('quien no escribe en la ficha no ve «por escribir»', (
      tester,
    ) async {
      // Una peluquería sin ficha clínica, o una profesional sin ese permiso.
      await pumpMyDay(
        tester,
        writes: false,
        viewer: const AgendaViewer(
          employeeId: 'carla',
          frontDesk: false,
          clinicalPermission: false,
        ),
        setup: (gateway) => gateway.anaVisit = VisitStatus.confirmed,
      );

      expect(find.text('Ana Torres'), findsNWidgets(2));
      expect(find.text('POR ESCRIBIR'), findsNothing);
      expect(find.text('Todo al día.'), findsNothing);
    });

    testWidgets(
      'quien puede reservar tiene a mano atender ahora y nueva cita',
      (tester) async {
        final asked = <String>[];
        await pumpMyDay(
          tester,
          onAttendNow: () => asked.add('ahora'),
          onNewAppointment: () => asked.add('cita'),
          setup: (gateway) => gateway.anaVisit = VisitStatus.confirmed,
        );

        await tester.tap(find.text('Atender ahora'));
        await tester.tap(find.text('Nueva cita'));
        expect(asked, ['ahora', 'cita']);
      },
    );

    testWidgets(
      'quien solo atiende marca la llegada de su clienta, sin destacarla',
      (tester) async {
        // Sin nadie en recepción, si no pudiera no empezaría su servicio.
        await pumpMyDay(
          tester,
          setup: (gateway) => gateway.anaVisit = VisitStatus.confirmed,
        );
        // No es su tarea de siempre: va como un botón más, no como el principal.
        expect(find.widgetWithText(FilledButton, 'Ha llegado'), findsNothing);

        await tester.tap(find.widgetWithText(OutlinedButton, 'Ha llegado'));
        await tester.pumpAndSettle();

        expect(gateway.actions.single.action, VisitAction.arrive);
        expect(find.text('Puede pasar'), findsNWidgets(2));
        // Y si fue un error, lo deshace desde la cita.
        await tester.tap(find.text('Abrir la cita'));
        await tester.pumpAndSettle();
        expect(find.text('Deshacer la llegada'), findsOneWidget);
      },
    );

    testWidgets('quien cobra sus citas ve las suyas por cobrar, y no la caja', (
      tester,
    ) async {
      final charged = <String>[];
      await pumpMyDay(
        tester,
        viewer: const AgendaViewer(
          employeeId: 'carla',
          frontDesk: false,
          clinicalPermission: true,
          charges: true,
        ),
        onCharge: (appointment) => charged.add(appointment.id),
        setup: (gateway) => gateway
          ..anaVisit = VisitStatus.completed
          ..anaLine = LineStatus.completed,
      );

      expect(find.text('Por cobrar'), findsOneWidget);
      expect(find.text('POR COBRAR'), findsOneWidget);
      // Cobra, pero la caja no la lleva ella.
      expect(find.textContaining('caja:'), findsNothing);

      await tester.tap(find.text('Cobrar'));
      expect(charged, [FakeAgendaGateway.anaId]);
    });

    testWidgets('quien lleva el mostrador marca la llegada sin abrir la cita', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        viewer: carlaAtDesk,
        setup: (gateway) => gateway.anaVisit = VisitStatus.confirmed,
      );
      expect(find.text('A CONTINUACIÓN'), findsOneWidget);
      // La caja está a la vista, y el centro sigue en marcha.
      expect(find.text('caja: en marcha'), findsOneWidget);

      await tester.tap(find.text('Ha llegado'));
      await tester.pumpAndSettle();

      expect(gateway.actions.single.action, VisitAction.arrive);
      expect(find.text('Puede pasar'), findsNWidgets(2));
      expect(find.text('Ha llegado'), findsNothing);
    });

    testWidgets('si la llegada no se puede marcar, lo dice', (tester) async {
      await pumpMyDay(
        tester,
        viewer: carlaAtDesk,
        setup: (gateway) => gateway
          ..anaVisit = VisitStatus.confirmed
          ..actionFailure = const AgendaFailure(AgendaFailureReason.unexpected),
      );

      await tester.tap(find.text('Ha llegado'));
      await tester.pumpAndSettle();

      expect(find.text('Algo ha fallado. Inténtalo de nuevo.'), findsOneWidget);
      expect(find.text('Ha llegado'), findsOneWidget);
    });

    testWidgets('quien lleva la caja ve lo que queda por cobrar y lo cobra', (
      tester,
    ) async {
      final charged = <String>[];
      await pumpMyDay(
        tester,
        viewer: carlaAtDesk,
        onCharge: (appointment) => charged.add(appointment.id),
        setup: (gateway) => gateway
          ..anaVisit = VisitStatus.completed
          ..anaLine = LineStatus.completed,
      );

      // En la línea del día ya no dice «Finalizada»: se iría sin pagar.
      expect(find.text('Por cobrar'), findsOneWidget);
      expect(find.text('Finalizada'), findsNothing);
      expect(find.text('POR COBRAR'), findsOneWidget);
      expect(find.text('S/\u00a090.00'), findsOneWidget);
      expect(find.text('10:00 · Limpieza facial'), findsOneWidget);

      await tester.tap(find.text('Cobrar'));
      expect(charged, [FakeAgendaGateway.anaId]);
    });

    testWidgets('un día sin citas ofrece atender a quien entre', (
      tester,
    ) async {
      final asked = <String>[];
      await pumpMyDay(
        tester,
        viewer: carlaAtDesk,
        onAttendNow: () => asked.add('ahora'),
        onNewAppointment: () => asked.add('cita'),
        setup: (gateway) => gateway.anaVisit = null,
      );

      expect(find.text('Hoy no tienes citas'), findsOneWidget);
      expect(
        find.text('Si llega alguien sin cita, se le atiende desde aquí.'),
        findsOneWidget,
      );
      // Una sola vez cada cosa: con el día vacío no se repiten arriba.
      await tester.tap(find.text('Atender ahora'));
      await tester.tap(find.text('Nueva cita'));
      expect(asked, ['ahora', 'cita']);
      // La caja sigue a la vista aunque ella no tenga citas.
      expect(find.textContaining('caja:'), findsOneWidget);
    });

    testWidgets('lo que cambia en otra tablet llega sin tocar nada', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        setup: (gateway) => gateway.anaVisit = VisitStatus.confirmed,
      );
      // Sale dos veces: arriba, como lo siguiente, y en la línea del día.
      expect(find.text('A CONTINUACIÓN'), findsOneWidget);
      // Son las 10:40 y su cita era a las 10:00: no es que aún no haya llegado, es que
      // va tarde. Se dice arriba y en la línea del día.
      expect(find.text('40 min tarde'), findsNWidgets(2));
      expect(find.text('Aún no ha llegado'), findsNothing);
      // La primera consulta solo deja apuntado desde dónde seguir preguntando.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      // Recepción marca la llegada desde su tablet.
      gateway
        ..anaVisit = VisitStatus.arrived
        ..anaSteps = [questionnaire]
        ..changedElsewhere = true;
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(find.text('Falta algo en recepción'), findsNWidgets(2));
    });

    testWidgets('un día sin citas lo dice', (tester) async {
      await pumpMyDay(tester, setup: (gateway) => gateway.anaVisit = null);

      expect(find.text('Hoy no tienes citas'), findsOneWidget);
      expect(
        find.text('En cuanto te reserven una, saldrá aquí.'),
        findsOneWidget,
      );
      expect(find.text('TU DÍA'), findsNothing);
      // Sin servicios no hay avance que enseñar.
      expect(find.textContaining('hechos'), findsNothing);
    });

    testWidgets('si no se puede cargar lo dice y deja reintentar', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        setup: (gateway) => gateway
          ..anaVisit = VisitStatus.confirmed
          ..myFlowsFailure = const AgendaFailure(
            AgendaFailureReason.unexpected,
          ),
      );
      expect(find.text('No se ha podido cargar tu día.'), findsOneWidget);

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Ana Torres'), findsNWidgets(2));
    });

    testWidgets('se pone al día al recargar la agenda', (tester) async {
      await pumpMyDay(
        tester,
        setup: (gateway) => gateway.anaVisit = VisitStatus.confirmed,
      );
      gateway.anaVisit = null;
      await tester.runAsync(
        () =>
            ProviderScope.containerOf(tester.element(find.byType(MyDayScreen)))
                .read(agendaControllerProvider.notifier)
                .reload(),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hoy no tienes citas'), findsOneWidget);
    });
  });
}
