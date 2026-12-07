import 'package:embed_staff/core/ui/camera/photo_capture.dart';
import 'package:embed_staff/features/agenda/application/agenda_controller.dart';
import 'package:embed_staff/features/agenda/application/agenda_ports.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_service.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/photo_moment.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_step.dart';
import 'package:embed_staff/features/agenda/presentation/session_photos_flow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import 'support/agenda_fakes.dart';
import 'support/session_fakes.dart';

/// Las fotos de antes de un servicio, con servidores y cámara de mentira. El servicio es el de Ana, que ya ha llegado.
void main() {
  setUpAll(loadAppFonts);

  late FakeAgendaGateway agenda;
  late FakeSessionGateway session;
  late int closed;

  const service = AppointmentService(
    lineId: 'linea-ana',
    serviceId: 'limpieza',
    serviceName: 'Limpieza facial',
    professionalId: 'carla',
    professionalName: 'Carla Rojas',
    startMinute: 10 * 60,
    price: 90,
    status: LineStatus.pending,
    requiresConsent: true,
  );
  const photosBefore = VisitStep(
    id: 'paso-fotos-antes',
    lineId: 'linea-ana',
    kind: VisitStepKind.photosBefore,
    actor: VisitStepActor.professional,
    status: VisitStepStatus.pending,
  );

  Future<void> pump(
    WidgetTester tester,
    Widget Function() screen, {
    void Function(FakeSessionGateway session)? setup,
  }) async {
    useTabletScreen(tester);
    agenda = FakeAgendaGateway()
      ..anaVisit = VisitStatus.arrived
      ..anaConsent = true
      ..anaSteps = const [photosBefore];
    session = FakeSessionGateway();
    setup?.call(session);
    closed = 0;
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
              // La agenda está siempre montada debajo: es quien se pone al día.
              ref.watch(agendaControllerProvider);
              return screen();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('fotos de antes', () {
    Widget screen() => SessionPhotosFlow(
      appointmentId: FakeAgendaGateway.anaId,
      service: service,
      about: 'Ana Torres',
      onClose: () => closed++,
    );

    testWidgets('se hacen una a una y van directas a la ficha', (tester) async {
      await pump(tester, screen);

      expect(find.text('Fotos de antes · Limpieza facial'), findsOneWidget);
      expect(find.text('FOTOS DE ANTES'), findsOneWidget);
      for (var photo = 1; photo <= 2; photo++) {
        await tester.tap(
          find.text(photo == 1 ? 'Hacer foto' : 'Hacer otra foto'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Disparar'));
        await tester.pumpAndSettle();
      }

      expect(session.photos, hasLength(2));
      expect(
        session.photos.map((photo) => photo.moment),
        everyElement(PhotoMoment.before),
      );
      expect(find.bySemanticsLabel('Foto 2'), findsOneWidget);

      await tester.tap(find.text('Listo'));
      expect(closed, 1);
    });

    testWidgets('las que la sesión ya tenía guardadas se ven al abrir', (
      tester,
    ) async {
      // Se hizo una antes y se salió de la pantalla: al volver, sigue ahí.
      await pump(
        tester,
        screen,
        setup: (session) => session.alreadySaved = [tinyPhoto],
      );

      expect(find.bySemanticsLabel('Foto 1'), findsOneWidget);
      // Ya no es la primera: se ofrece hacer otra, y la nueva es la segunda.
      expect(find.text('Hacer foto'), findsNothing);
      await tester.tap(find.text('Hacer otra foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Disparar'));
      await tester.pumpAndSettle();

      expect(session.photos, hasLength(1));
      expect(find.bySemanticsLabel('Foto 2'), findsOneWidget);
    });

    testWidgets(
      'sin la respuesta de la clienta a la autorización no se hacen',
      (tester) async {
        await pump(tester, screen);
        agenda.anaSteps = const [
          VisitStep(
            id: 'paso-autorizacion',
            kind: VisitStepKind.photoAuthorization,
            actor: VisitStepActor.client,
            status: VisitStepStatus.pending,
          ),
          photosBefore,
        ];
        await tester.runAsync(
          () => ProviderScope.containerOf(
            tester.element(find.byType(SessionPhotosFlow)),
          ).read(agendaControllerProvider.notifier).reload(),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hacer foto'), findsNothing);
        expect(find.textContaining('Falta su respuesta'), findsOneWidget);
        // Omitirlas, con su motivo, sigue siendo posible.
        expect(find.text('Omitir las fotos, con motivo'), findsOneWidget);
      },
    );

    testWidgets('se pueden omitir con su motivo', (tester) async {
      await pump(tester, screen);

      await tester.tap(find.text('Omitir las fotos, con motivo'));
      await tester.pumpAndSettle();
      // Sin motivo no se omiten.
      await tester.tap(find.text('Omitir el paso'));
      await tester.pumpAndSettle();
      expect(agenda.skipped, isEmpty);

      await tester.enterText(find.byType(TextField), 'No quiso');
      await tester.pump();
      await tester.tap(find.text('Omitir el paso'));
      await tester.pumpAndSettle();

      expect(agenda.skipped.single.stepId, 'paso-fotos-antes');
      expect(find.text('Se han omitido.'), findsOneWidget);
    });
  });
}
