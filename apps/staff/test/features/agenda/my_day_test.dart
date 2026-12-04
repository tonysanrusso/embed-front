import 'package:embed_staff/features/agenda/domain/model/earlier_note.dart';
import 'package:embed_staff/features/agenda/application/agenda_controller.dart';
import 'package:embed_staff/features/agenda/application/agenda_ports.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_viewer.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_service.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/my_day.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_flow.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_step.dart';
import 'package:embed_staff/features/agenda/presentation/my_day_screen.dart';
import 'package:embed_staff/features/agenda/presentation/session_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embed_shared/api/no_retry.dart';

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
      void Function(SessionTask task, AppointmentService service)? onSession,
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
              onMoveAppointment: null,
              onHandOver: (_) {},
              onCompleteData: (_) {},
              onCharge: null,
              onDepositLeft: null,
              onSession: (task, _, service) => onSession?.call(task, service),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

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

    testWidgets('lo que cambia en otra tablet llega sin tocar nada', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        setup: (gateway) => gateway.anaVisit = VisitStatus.confirmed,
      );
      // Sale dos veces: arriba, como lo siguiente, y en la línea del día.
      expect(find.text('A CONTINUACIÓN'), findsOneWidget);
      expect(find.text('Aún no ha llegado'), findsNWidgets(2));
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
