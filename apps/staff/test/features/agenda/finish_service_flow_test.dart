import 'package:embed_staff/features/agenda/application/agenda_controller.dart';
import 'package:embed_staff/features/agenda/application/agenda_ports.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_service.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/core/ui/camera/photo_capture.dart';
import 'package:embed_staff/features/agenda/domain/model/photo_moment.dart';
import 'package:embed_staff/features/agenda/domain/model/session_note.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_step.dart';
import 'package:embed_staff/features/agenda/presentation/finish_service_flow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import 'support/agenda_fakes.dart';
import 'support/session_fakes.dart';

/// Finalizar un servicio con las notas de su sesión, con servidores de mentira. El servicio
/// es el de Ana, en curso, y sus notas llevan la plantilla del láser.
void main() {
  setUpAll(loadAppFonts);

  late FakeAgendaGateway agenda;
  late FakeSessionGateway session;
  late int closed;

  /// Lo que se le dice a quien lo ha hecho al acabar; `null` si no se llegó a guardar.
  String? outcome;

  const notesStep = VisitStep(
    id: 'paso-notas',
    lineId: 'linea-ana',
    kind: VisitStepKind.sessionNotes,
    actor: VisitStepActor.professional,
    status: VisitStepStatus.pending,
  );
  const photosStep = VisitStep(
    id: 'paso-fotos-despues',
    lineId: 'linea-ana',
    kind: VisitStepKind.photosAfter,
    actor: VisitStepActor.professional,
    status: VisitStepStatus.pending,
  );

  AppointmentService anaService(LineStatus status) => AppointmentService(
    lineId: 'linea-ana',
    serviceId: 'limpieza',
    serviceName: 'Limpieza facial',
    professionalId: 'carla',
    professionalName: 'Carla Rojas',
    startMinute: 10 * 60,
    price: 90,
    status: status,
    requiresConsent: false,
  );

  Future<void> pumpFinish(
    WidgetTester tester, {
    bool finishing = true,
    List<VisitStep> steps = const [notesStep, photosStep],
    void Function(FakeSessionGateway session)? setup,
  }) async {
    useTabletScreen(tester);
    agenda = FakeAgendaGateway()
      ..anaVisit = VisitStatus.inProgress
      ..anaLine = finishing ? LineStatus.inProgress : LineStatus.completed
      ..anaSteps = steps;
    session = FakeSessionGateway();
    setup?.call(session);
    closed = 0;
    outcome = null;
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          agendaGatewayProvider.overrideWithValue(agenda),
          offlineOutboxProvider.overrideWithValue(FakeOfflineOutbox()),
          sessionGatewayProvider.overrideWithValue(session),
          photoCaptureProvider.overrideWithValue(fakeCamera),
        ],
        child: inApp(
          Consumer(
            builder: (context, ref, _) {
              // La agenda está siempre montada debajo: es quien finaliza y se pone al día.
              ref.watch(agendaControllerProvider);
              return FinishServiceFlow(
                appointmentId: FakeAgendaGateway.anaId,
                service: anaService(
                  finishing ? LineStatus.inProgress : LineStatus.completed,
                ),
                about: 'Ana Torres',
                finishing: finishing,
                onClose: () => closed++,
                onDone: (message) => outcome = message,
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('se finaliza dejando escritas las notas de la sesión', (
    tester,
  ) async {
    await pumpFinish(tester);

    expect(find.text('Finalizar · Limpieza facial'), findsOneWidget);
    expect(find.text('Ana Torres'), findsOneWidget);
    expect(find.text('NOTAS DE LA SESIÓN'), findsOneWidget);
    // Sin nada escrito no se pueden dar por terminadas, y se dice por qué.
    expect(
      find.text('Escribe algo para darlas por terminadas.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Finalizar servicio'));
    await tester.pumpAndSettle();
    expect(session.saved, isEmpty);
    expect(agenda.serviceActions, isEmpty);

    await tester.tap(find.text('III'));
    await tester.pump();
    // Falta la zona, que es obligatoria.
    expect(
      find.text('Para darlas por terminadas faltan los campos con *.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Zona *'),
      'Piernas completas',
    );
    // Un número mal escrito se avisa en su campo y no deja terminar.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Potencia'),
      'mucha',
    );
    await tester.pump();
    expect(find.text('Escribe un número'), findsOneWidget);
    await tester.tap(find.text('Finalizar servicio'));
    await tester.pumpAndSettle();
    expect(session.saved, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Potencia'),
      '14,5',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Observaciones'),
      ' Buena tolerancia. ',
    );
    await tester.pump();
    await tester.tap(find.text('Finalizar servicio'));
    await tester.pumpAndSettle();

    // Primero la nota, terminada y con el número con punto; después, el servicio.
    expect(session.saved.single.complete, isTrue);
    expect(session.saved.single.lineId, 'linea-ana');
    expect(session.saved.single.values, {
      'Fototipo': 'III',
      'Zona': 'Piernas completas',
      'Potencia': '14.5',
    });
    expect(session.saved.single.observations, ' Buena tolerancia. ');
    expect(agenda.serviceActions.single.kind, 'finish');
    expect(outcome, 'Servicio finalizado, con sus notas.');
  });

  testWidgets('se puede finalizar y dejar las notas para después', (
    tester,
  ) async {
    await pumpFinish(tester);

    // Sin nada escrito no hay nota que guardar: solo se finaliza.
    await tester.tap(find.text('Finalizar y dejar las notas para después'));
    await tester.pumpAndSettle();

    expect(session.saved, isEmpty);
    expect(agenda.serviceActions.single.kind, 'finish');
    expect(outcome, 'Servicio finalizado. Sus notas quedan pendientes.');
  });

  testWidgets('lo escrito a medias se guarda sin dar la nota por terminada', (
    tester,
  ) async {
    await pumpFinish(tester);

    await tester.tap(find.text('II'));
    await tester.pump();
    await tester.tap(find.text('Finalizar y dejar las notas para después'));
    await tester.pumpAndSettle();

    expect(session.saved.single.complete, isFalse);
    expect(session.saved.single.values, {'Fototipo': 'II'});
    expect(agenda.serviceActions.single.kind, 'finish');
  });

  testWidgets('con el servicio ya finalizado se completan sus notas', (
    tester,
  ) async {
    await pumpFinish(
      tester,
      finishing: false,
      setup: (session) => session.stored = const SessionNote(
        fields: laserFields,
        values: {'Fototipo': 'II'},
        observations: 'Pendiente de anotar la potencia.',
        complete: false,
      ),
    );

    expect(find.text('Notas · Limpieza facial'), findsOneWidget);
    // Lo que se guardó a medias ya está puesto.
    expect(find.text('Pendiente de anotar la potencia.'), findsOneWidget);
    expect(find.text('Finalizar servicio'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Zona *'),
      'Axilas',
    );
    await tester.pump();
    await tester.tap(find.text('Dar las notas por terminadas'));
    await tester.pumpAndSettle();

    expect(session.saved.single.complete, isTrue);
    expect(session.saved.single.values, {'Fototipo': 'II', 'Zona': 'Axilas'});
    // El servicio ya estaba finalizado: no se finaliza otra vez.
    expect(agenda.serviceActions, isEmpty);
    expect(outcome, 'Notas terminadas.');
  });

  testWidgets('sin plantilla la nota es un texto libre', (tester) async {
    await pumpFinish(
      tester,
      setup: (session) => session.stored = const SessionNote(
        fields: [],
        values: {},
        complete: false,
      ),
    );

    expect(find.byType(TextFormField), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextField, 'Observaciones'),
      'Sin incidencias.',
    );
    await tester.pump();
    await tester.tap(find.text('Finalizar servicio'));
    await tester.pumpAndSettle();

    expect(session.saved.single.values, isEmpty);
    expect(session.saved.single.observations, 'Sin incidencias.');
    expect(session.saved.single.complete, isTrue);
  });

  testWidgets('si la nota no se guarda, el servicio sigue en curso', (
    tester,
  ) async {
    await pumpFinish(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Observaciones'),
      'Sin incidencias.',
    );
    await tester.tap(find.text('I'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Zona *'),
      'Axilas',
    );
    await tester.pump();
    session.failure = const AgendaFailure(AgendaFailureReason.unreachable);

    await tester.tap(find.text('Finalizar servicio'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No hay conexión con el servidor. Comprueba el wifi e inténtalo de nuevo.',
      ),
      findsOneWidget,
    );
    expect(agenda.serviceActions, isEmpty);
    expect(outcome, isNull);
    // Lo escrito sigue ahí para reintentar.
    expect(find.text('Sin incidencias.'), findsOneWidget);
  });

  testWidgets('las fotos de después se hacen al lado y van a la ficha', (
    tester,
  ) async {
    await pumpFinish(tester);

    expect(find.text('FOTOS DE DESPUÉS'), findsOneWidget);
    await tester.tap(find.text('Hacer foto'));
    await tester.pumpAndSettle();
    // La cámara tapa la pantalla; salir de ella sin disparar no guarda nada.
    await tester.tap(find.text('Salir de la cámara'));
    await tester.pumpAndSettle();
    expect(session.photos, isEmpty);

    await tester.tap(find.text('Hacer foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disparar'));
    await tester.pumpAndSettle();

    expect(session.photos.single.lineId, 'linea-ana');
    expect(session.photos.single.moment, PhotoMoment.after);
    expect(session.photos.single.photo, tinyPhoto);
    expect(find.bySemanticsLabel('Foto 1'), findsOneWidget);
    expect(find.text('Hacer otra foto'), findsOneWidget);
    // Con una foto hecha ya no hay nada que omitir.
    expect(find.text('Omitir las fotos, con motivo'), findsNothing);
    // Hacer fotos no se lleva lo que se estaba escribiendo ni finaliza nada.
    expect(agenda.serviceActions, isEmpty);
    expect(find.text('NOTAS DE LA SESIÓN'), findsOneWidget);
  });

  testWidgets('escribir notas y hacer una foto no se pisan', (tester) async {
    await pumpFinish(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Observaciones'),
      'Sin incidencias.',
    );
    await tester.tap(find.text('IV'));
    await tester.pump();

    await tester.tap(find.text('Hacer foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disparar'));
    await tester.pumpAndSettle();

    expect(find.text('Sin incidencias.'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Zona\u00A0*'),
      'Axilas',
    );
    await tester.pump();
    await tester.tap(find.text('Finalizar servicio'));
    await tester.pumpAndSettle();
    expect(session.saved.single.values, {'Fototipo': 'IV', 'Zona': 'Axilas'});
    expect(session.saved.single.observations, 'Sin incidencias.');
  });

  testWidgets('las fotos se omiten con su motivo', (tester) async {
    await pumpFinish(tester);

    await tester.tap(find.text('Omitir las fotos, con motivo'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Otro motivo'),
      'La clienta tenía prisa',
    );
    await tester.pump();
    await tester.tap(find.text('Omitir el paso'));
    await tester.pumpAndSettle();

    expect(agenda.skipped.single.stepId, 'paso-fotos-despues');
    expect(agenda.skipped.single.reasonText, 'La clienta tenía prisa');
    expect(find.text('Se han omitido.'), findsOneWidget);
    expect(find.text('Hacer foto'), findsNothing);
  });

  testWidgets('si la clienta no autoriza fotos, lo dice y no se guarda', (
    tester,
  ) async {
    await pumpFinish(tester);
    await tester.tap(find.text('Hacer foto'));
    await tester.pumpAndSettle();
    session.failure = const AgendaFailure(
      AgendaFailureReason.photosNotAuthorized,
    );
    await tester.tap(find.text('Disparar'));
    await tester.pumpAndSettle();

    expect(
      find.text('No ha autorizado fotos de sus sesiones.'),
      findsOneWidget,
    );
    expect(session.photos, isEmpty);
    expect(find.bySemanticsLabel('Foto 1'), findsNothing);
  });

  testWidgets('un servicio sin notas solo lleva sus fotos y se finaliza', (
    tester,
  ) async {
    await pumpFinish(tester, steps: const [photosStep]);

    expect(find.text('NOTAS DE LA SESIÓN'), findsNothing);
    expect(
      find.text('Este servicio no lleva notas de sesión.'),
      findsOneWidget,
    );
    expect(find.text('FOTOS DE DESPUÉS'), findsOneWidget);

    await tester.tap(find.text('Finalizar servicio'));
    await tester.pumpAndSettle();

    expect(session.saved, isEmpty);
    expect(agenda.serviceActions.single.kind, 'finish');
    expect(outcome, 'Servicio finalizado.');
  });

  testWidgets('sin fotos que hacer no hay lateral', (tester) async {
    await pumpFinish(tester, steps: const [notesStep]);
    expect(find.text('FOTOS DE DESPUÉS'), findsNothing);
    expect(find.text('NOTAS DE LA SESIÓN'), findsOneWidget);
  });
  testWidgets('se puede volver a la cita sin tocar nada', (tester) async {
    await pumpFinish(tester);
    await tester.tap(find.byTooltip('Volver a la cita'));
    expect(closed, 1);
    expect(agenda.serviceActions, isEmpty);
  });

  testWidgets('con el teclado en pantalla no se descuadra', (tester) async {
    await pumpFinish(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Observaciones'),
      'Sin incidencias.',
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
