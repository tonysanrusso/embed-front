import 'package:embed_staff/features/agenda/application/agenda_controller.dart';
import 'package:embed_staff/features/agenda/application/agenda_ports.dart';
import 'package:embed_staff/features/agenda/domain/model/day_opening.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry_state.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_viewer.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_service.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_action.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_outcome.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_step.dart';
import 'package:embed_staff/features/agenda/domain/model/offline_action.dart';
import 'package:embed_staff/features/agenda/presentation/widgets/appointment_panel.dart';
import 'package:embed_staff/features/agenda/presentation/widgets/now_strip.dart';
import 'package:embed_staff/features/agenda/presentation/widgets/day_notice.dart';
import 'package:embed_staff/features/agenda/presentation/agenda_screen.dart';
import 'package:embed_staff/features/agenda/presentation/widgets/block_panel.dart';
import 'package:embed_staff/features/agenda/presentation/session_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import 'support/agenda_fakes.dart';

/// La vista del día de la agenda, con un servidor de mentira.
void main() {
  setUpAll(loadAppFonts);

  late FakeAgendaGateway gateway;

  // Rosa lleva la recepción; Carla es la profesional de la cita de Ana; Marta, otra.
  const reception = AgendaViewer(
    employeeId: 'rosa',
    frontDesk: true,
    clinicalPermission: false,
  );
  const carla = AgendaViewer(
    employeeId: 'carla',
    frontDesk: false,
    clinicalPermission: true,
  );
  const marta = AgendaViewer(
    employeeId: 'marta',
    frontDesk: false,
    clinicalPermission: true,
  );

  Future<void> pumpAgenda(
    WidgetTester tester, {
    AgendaFailure? failure,
    VoidCallback? onNewAppointment,
    void Function(String professionalId, int minute)? onBookAt,
    AgendaViewer viewer = reception,
    void Function(AgendaAppointment appointment, DateTime day)? onMove,
    ValueChanged<AgendaAppointment>? onHandOver,
    ValueChanged<AgendaAppointment>? onCompleteData,
    ValueChanged<AgendaAppointment>? onCharge,
    void Function(AgendaAppointment appointment, VisitOutcome outcome)?
    onDepositLeft,
    void Function(AgendaAppointment appointment, DateTime day)? onSlotFreed,
    void Function(SessionTask task, AppointmentService service)? onSession,
    VisitStatus? anaVisit = VisitStatus.confirmed,
    void Function(FakeAgendaGateway gateway)? setup,
  }) async {
    useTabletScreen(tester);
    gateway = FakeAgendaGateway()
      ..failure = failure
      ..anaVisit = anaVisit;
    setup?.call(gateway);
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          agendaGatewayProvider.overrideWithValue(gateway),
          offlineOutboxProvider.overrideWithValue(FakeOfflineOutbox()),
        ],
        child: inApp(
          AgendaScreen(
            active: true,
            viewer: viewer,
            onNewAppointment: onNewAppointment,
            onBookAt: onBookAt,
            onAttendNow: onNewAppointment,
            onWaitlist: null,
            onSlotFreed: onSlotFreed ?? (_, _) {},
            onMoveAppointment: onMove,
            onHandOver: onHandOver ?? (_) {},
            onCompleteData: onCompleteData ?? (_) {},
            onCharge: onCharge,
            onDepositLeft: onDepositLeft,
            onSession: (task, _, service) => onSession?.call(task, service),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Abre el detalle de la cita de Ana tocándola en la rejilla.
  Future<void> openAna(WidgetTester tester) async {
    await tester.tap(find.text('Ana Torres'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'a una cita de un día que aún no ha llegado no se le marca la llegada ni la falta',
    (tester) async {
      await pumpAgenda(tester);
      // Hoy sí.
      await openAna(tester);
      expect(find.text('Ha llegado'), findsOneWidget);
      expect(find.text('No se ha presentado'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar el detalle'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Día siguiente'));
      await tester.pumpAndSettle();
      await openAna(tester);
      expect(find.text('Ha llegado'), findsNothing);
      expect(find.text('No se ha presentado'), findsNothing);
      // Lo demás sigue: se confirma, se cambia o se cancela.
      expect(find.text('Confirmar'), findsNothing);
      expect(find.text('Cancelar'), findsOneWidget);
    },
  );

  group('el día por espacio', () {
    testWidgets('sin espacios en el centro no se ofrece', (tester) async {
      await pumpAgenda(tester);

      expect(find.text('Día'), findsOneWidget);
      expect(find.text('Semana'), findsOneWidget);
      expect(find.text('Espacios'), findsNothing);
    });

    testWidgets(
      'cada espacio con lo que lo ocupa, quién lo hace y sus bloqueos; la cita se abre',
      (tester) async {
        await pumpAgenda(tester, setup: (gateway) => gateway.withRooms = true);
        // Por profesional, como siempre: sus columnas y sin decir quién lo hace.
        expect(find.text('Carla Rojas'), findsOneWidget);
        expect(find.text('Cabina 1'), findsNothing);

        await tester.tap(find.text('Espacios'));
        await tester.pumpAndSettle();

        expect(find.text('Cabina 1'), findsOneWidget);
        expect(find.text('Sillón'), findsOneWidget);
        expect(find.text('Carla Rojas'), findsNothing);
        expect(find.text('Limpieza facial · Carla Rojas'), findsOneWidget);
        // Lo que no ocupa ningún espacio no sale aquí.
        expect(find.text('Diseño de cejas'), findsNothing);
        expect(find.text('Avería'), findsOneWidget);

        // Un rato libre de un espacio no reserva ni bloquea nada.
        await tester.tapAt(
          tester.getCenter(find.text('Sillón')) + const Offset(0, 120),
        );
        await tester.pumpAndSettle();
        expect(find.text('Bloquear este rato'), findsNothing);

        await openAna(tester);
        expect(find.byTooltip('Cerrar el detalle'), findsOneWidget);
        expect(find.text('Ha llegado'), findsOneWidget);
      },
    );
  });

  group('lo que recepción tiene entre manos', () {
    testWidgets('quien ha llegado y espera sale arriba, y se abre desde ahí', (
      tester,
    ) async {
      await pumpAgenda(tester, anaVisit: VisitStatus.arrived);

      expect(find.byType(NowStrip), findsOneWidget);
      expect(find.text('ESPERAN'), findsOneWidget);
      expect(find.text('POR COBRAR'), findsNothing);
      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Ana Torres · 10:00'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppointmentPanel), findsOneWidget);
    });

    testWidgets('quien ha terminado y no ha pagado sale con lo que debe', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.completed,
        setup: (gateway) => gateway.anaLine = LineStatus.completed,
      );

      expect(find.text('POR COBRAR'), findsOneWidget);
      expect(find.text('ESPERAN'), findsNothing);
      expect(
        find.widgetWithText(OutlinedButton, 'Ana Torres · S/\u00A090.00'),
        findsOneWidget,
      );
    });

    testWidgets('pagada, o sin nadie esperando, no hay franja', (tester) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.completed,
        setup: (gateway) => gateway
          ..anaLine = LineStatus.completed
          ..anaPayment = PaymentStatus.paid,
      );

      expect(find.byType(NowStrip), findsNothing);
    });

    testWidgets('es cosa de recepción: una profesional no la ve', (
      tester,
    ) async {
      await pumpAgenda(tester, viewer: carla, anaVisit: VisitStatus.arrived);

      expect(find.byType(NowStrip), findsNothing);
    });
  });

  group('un día que no es corriente', () {
    testWidgets(
      'con citas, se dice encima de la rejilla y las citas siguen ahí',
      (tester) async {
        await pumpAgenda(
          tester,
          setup: (gateway) => gateway.opening = const DayOpening(
            kind: DayOpeningKind.closure,
            occasion: 'Inventario',
          ),
        );

        expect(
          find.text('El centro cierra este día: Inventario.'),
          findsOneWidget,
        );
        expect(find.byType(DayNoticeStrip), findsOneWidget);
        expect(find.text('Ana Torres'), findsOneWidget);
      },
    );

    testWidgets('sin nada que pintar, se dice en el centro de la pantalla', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        setup: (gateway) => gateway
          ..nobody = true
          ..opening = const DayOpening(
            kind: DayOpeningKind.holiday,
            occasion: 'Navidad',
          ),
      );

      expect(find.text('Feriado: Navidad. El centro no abre.'), findsOneWidget);
      expect(find.byType(DayNoticeStrip), findsNothing);
      // No abre: no hace falta decir además que nadie tiene turno.
      expect(
        find.text('No hay profesionales en turno este día.'),
        findsNothing,
      );
    });

    testWidgets(
      'si abre con otro horario y nadie tiene turno, se dicen las dos cosas',
      (tester) async {
        await pumpAgenda(
          tester,
          setup: (gateway) => gateway
            ..nobody = true
            ..opening = const DayOpening(
              kind: DayOpeningKind.open,
              hours: [MinuteSpan(9 * 60, 14 * 60)],
              ownHours: true,
              occasion: 'Nochebuena',
            ),
        );

        expect(
          find.text('Horario especial, de 9:00 a 14:00: Nochebuena.'),
          findsOneWidget,
        );
        expect(
          find.text('No hay profesionales en turno este día.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('un día corriente no lleva aviso', (tester) async {
      await pumpAgenda(tester);

      expect(find.byType(DayNoticeStrip), findsNothing);
    });
  });

  group('bloquear la agenda de una profesional', () {
    /// Toca un rato libre de Marta: media hora después de su formación.
    Future<void> tapFree(WidgetTester tester) async {
      final block = tester.getRect(find.text('Formación'));
      await tester.tapAt(block.topLeft + const Offset(20, 170));
      await tester.pumpAndSettle();
    }

    testWidgets('recepción bloquea un rato tocando donde está libre', (
      tester,
    ) async {
      await pumpAgenda(tester);
      await tapFree(tester);
      expect(find.text('Bloquear la agenda'), findsOneWidget);
      expect(
        find.text('Marta Díaz · miércoles, 18 de noviembre'),
        findsOneWidget,
      );
      // Empieza donde se ha tocado, redondeado, y dura una hora.
      expect(find.text('13:30'), findsOneWidget);
      expect(find.text('14:30'), findsOneWidget);
      // Sin motivo no se bloquea.
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Bloquear'))
            .onPressed,
        isNull,
      );

      await tester.tap(find.byTooltip('Después: Hasta'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), ' Reunión ');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Bloquear'));
      await tester.pumpAndSettle();

      expect(gateway.addedBlocks.single, (
        professionalId: 'marta',
        start: 13 * 60 + 30,
        end: 14 * 60 + 45,
        reason: 'Reunión',
      ));
      expect(find.text('Bloquear la agenda'), findsNothing);
    });

    testWidgets('avisa de las citas que ya tiene en ese rato, sin tocarlas', (
      tester,
    ) async {
      await pumpAgenda(tester);
      await tapFree(tester);
      expect(find.textContaining('en ese rato'), findsNothing);
      // De 13:30 hacia atrás hasta las 11:00: pisa la cita de 10:30 a 11:15.
      for (var step = 0; step < 10; step++) {
        await tester.tap(find.byTooltip('Antes: Desde'));
        await tester.pump();
      }
      expect(
        find.descendant(
          of: find.byType(BlockPanel),
          matching: find.text('11:00'),
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Tiene 1 cita en ese rato. Sigue en pie: muévela si hace falta.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(gateway.addedBlocks, isEmpty);
    });

    testWidgets('un bloqueo se abre al tocarlo, y se quita', (tester) async {
      await pumpAgenda(tester);
      await tester.tap(find.text('Formación'));
      await tester.pumpAndSettle();
      expect(find.text('De 12:00 a 13:00'), findsOneWidget);
      await tester.tap(find.text('Quitar el bloqueo'));
      await tester.pumpAndSettle();
      expect(gateway.removedBlocks, ['formacion']);
      expect(find.text('Formación'), findsNothing);
    });

    testWidgets('una profesional no bloquea ni quita bloqueos', (tester) async {
      await pumpAgenda(tester, viewer: marta);
      await tester.tap(find.text('Formación'));
      await tester.pumpAndSettle();
      expect(find.text('Quitar el bloqueo'), findsNothing);
      await tapFree(tester);
      expect(find.text('Bloquear la agenda'), findsNothing);
    });

    testWidgets(
      'quien reserva y bloquea elige qué hacer con el rato libre: reservar ahí',
      (tester) async {
        final booked = <(String, int)>[];
        await pumpAgenda(
          tester,
          onBookAt: (professionalId, minute) =>
              booked.add((professionalId, minute)),
        );
        await tapFree(tester);
        // Dice de quién es el rato y a qué hora, y ofrece las dos cosas.
        expect(find.text('Libre a las 13:30'), findsOneWidget);
        expect(
          find.text('Marta Díaz · miércoles, 18 de noviembre'),
          findsOneWidget,
        );
        expect(find.text('Bloquear la agenda'), findsNothing);

        await tester.tap(find.text('Reservar una cita aquí'));
        await tester.pumpAndSettle();
        expect(booked, [('marta', 13 * 60 + 30)]);
        expect(find.text('Libre a las 13:30'), findsNothing);
      },
    );

    testWidgets('desde el rato libre también se pasa a bloquearlo', (
      tester,
    ) async {
      final booked = <(String, int)>[];
      await pumpAgenda(
        tester,
        onBookAt: (professionalId, minute) =>
            booked.add((professionalId, minute)),
      );
      await tapFree(tester);
      await tester.tap(find.text('Bloquear este rato'));
      await tester.pumpAndSettle();

      // El bloqueo empieza en la misma hora que se tocó.
      expect(find.text('Bloquear la agenda'), findsOneWidget);
      expect(find.text('13:30'), findsOneWidget);
      expect(find.text('Libre a las 13:30'), findsNothing);
      expect(booked, isEmpty);
    });

    testWidgets(
      'una profesional con permiso de agenda va derecha a reservar: no bloquea',
      (tester) async {
        final booked = <(String, int)>[];
        await pumpAgenda(
          tester,
          viewer: marta,
          onBookAt: (professionalId, minute) =>
              booked.add((professionalId, minute)),
        );
        await tapFree(tester);
        expect(booked, [('marta', 13 * 60 + 30)]);
        expect(find.text('Bloquear este rato'), findsNothing);
      },
    );
  });

  group('sin conexión', () {
    const start = 'Iniciar · Limpieza facial';
    const finish = 'Finalizar · Limpieza facial';

    /// Pasa el rato que tarda la agenda en volver a preguntar al servidor.
    Future<void> pulse(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    }

    testWidgets('se dice, la llegada se apunta y se envía al volver', (
      tester,
    ) async {
      await pumpAgenda(tester);
      expect(find.textContaining('Sin conexión'), findsNothing);
      gateway.offline = true;
      await pulse(tester);
      expect(
        find.textContaining('La agenda se ve como estaba'),
        findsOneWidget,
      );

      await openAna(tester);
      await tester.tap(find.text('Ha llegado'));
      await tester.pumpAndSettle();
      // No ha ido al servidor, pero en la agenda ya está llegada.
      expect(gateway.actions, isEmpty);
      expect(find.text('Ha llegado'), findsNothing);
      expect(
        find.textContaining('Hay 1 cosa apuntada en la tablet'),
        findsOneWidget,
      );

      gateway.offline = false;
      await pulse(tester);
      expect(gateway.synced.single.kind, OfflineActionKind.arrived);
      expect(gateway.synced.single.appointmentId, FakeAgendaGateway.anaId);
      expect(
        find.text(
          'Ha vuelto la conexión: se ha enviado lo que se apuntó sin ella.',
        ),
        findsOneWidget,
      );
      // El detalle de la cita tapa la agenda: se cierra para leer el aviso.
      await tester.tap(find.byTooltip('Cerrar el detalle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ha vuelto la conexión'), findsNothing);
    });

    testWidgets(
      'un servicio se inicia y se finaliza, preguntando por las alertas',
      (tester) async {
        await pumpAgenda(tester, anaVisit: VisitStatus.arrived);
        gateway.offline = true;
        await openAna(tester);

        await tester.tap(find.text(start));
        await tester.pumpAndSettle();
        // Sin conexión no se sabe si tiene alertas: se pregunta igual.
        expect(
          find.textContaining('Sin conexión no se puede saber si su ficha'),
          findsOneWidget,
        );
        await tester.tap(find.text('Se ha tenido en cuenta'));
        await tester.pump();
        await tester.tap(find.text('Iniciar servicio'));
        await tester.pumpAndSettle();
        expect(gateway.serviceActions, isEmpty);
        expect(find.text('10:00 · Carla Rojas'), findsOneWidget);
        expect(find.text('En curso'), findsWidgets);

        await tester.tap(find.text(finish));
        await tester.pumpAndSettle();
        expect(gateway.serviceActions, isEmpty);
        expect(
          find.textContaining('Hay 2 cosas apuntadas en la tablet'),
          findsOneWidget,
        );

        gateway.offline = false;
        await pulse(tester);
        // Van en el orden en que ocurrieron, y la primera dice que se tuvieron en cuenta.
        expect(gateway.synced.map((action) => action.kind), [
          OfflineActionKind.lineStarted,
          OfflineActionKind.lineFinished,
        ]);
        expect(gateway.synced.first.alertsAcknowledged, isTrue);
        expect(gateway.synced.first.lineId, 'linea-ana');
        expect(
          find.textContaining('se han enviado las 2 cosas'),
          findsOneWidget,
        );
      },
    );

    testWidgets('lo que el servidor no admite al volver, se dice', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        setup: (gateway) => gateway.rejects = {OfflineActionKind.arrived},
      );
      gateway.offline = true;
      await openAna(tester);
      await tester.tap(find.text('Ha llegado'));
      await tester.pumpAndSettle();

      gateway.offline = false;
      await pulse(tester);
      expect(
        find.text('Ha vuelto la conexión. 1 no se ha podido aplicar:'),
        findsOneWidget,
      );
      expect(
        find.text(
          'La llegada · Ana Torres · Limpieza facial: La cita ya no está como '
          'estaba',
        ),
        findsNothing,
      );
      expect(
        find.text('La llegada · Ana Torres: La cita ya no está como estaba'),
        findsOneWidget,
      );
      // Y la agenda vuelve a enseñar lo que dice el servidor: sigue sin llegar.
      expect(find.text('Ha llegado'), findsOneWidget);
    });

    testWidgets('lo demás no se apunta: dice que no hay conexión', (
      tester,
    ) async {
      await pumpAgenda(tester, anaVisit: VisitStatus.booked);
      gateway.offline = true;
      await openAna(tester);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(gateway.actions, isEmpty);
      expect(find.textContaining('Hay 1 cosa apuntada'), findsNothing);
      // Sigue pudiéndose confirmar cuando vuelva.
      expect(find.text('Confirmar'), findsOneWidget);
    });
  });

  group('el plazo del adelanto', () {
    testWidgets('dice hasta cuándo se guarda el hueco, y se le da un día más', (
      tester,
    ) async {
      await pumpAgenda(tester, anaVisit: VisitStatus.pendingDeposit);
      await openAna(tester);
      expect(
        find.text(
          'Se le guarda el hueco hasta el jueves, 19 de noviembre, a las '
          '10:00.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Dar un día más'));
      await tester.pumpAndSettle();
      expect(gateway.extended.single, (
        id: FakeAgendaGateway.anaId,
        due: DateTime(2026, 11, 20, 10),
      ));
      expect(
        find.textContaining('hasta el viernes, 20 de noviembre'),
        findsOneWidget,
      );
    });

    testWidgets('vencido, se dice; y el día más cuenta desde ahora', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.pendingDeposit,
        setup: (gateway) => gateway.anaDepositDue = DateTime(2026, 11, 18, 9),
      );
      await openAna(tester);
      expect(
        find.textContaining(
          'El plazo venció el miércoles, 18 de noviembre, a las 09:00.',
        ),
        findsOneWidget,
      );
      expect(find.text('Plazo vencido'), findsOneWidget);
      await tester.tap(find.text('Dar un día más'));
      await tester.pumpAndSettle();
      // Son las 10:40 del miércoles.
      expect(gateway.extended.single.due, DateTime(2026, 11, 19, 10, 40));
    });

    testWidgets('una profesional lo ve, pero no da más plazo', (tester) async {
      await pumpAgenda(
        tester,
        viewer: marta,
        anaVisit: VisitStatus.pendingDeposit,
      );
      await openAna(tester);
      expect(find.textContaining('Se le guarda el hueco'), findsOneWidget);
      expect(find.text('Dar un día más'), findsNothing);
    });
  });

  group('atender la cita', () {
    const start = 'Iniciar · Limpieza facial';
    const finish = 'Finalizar · Limpieza facial';

    testWidgets(
      'recepción inicia y finaliza el servicio en nombre de su profesional',
      (tester) async {
        await pumpAgenda(tester, anaVisit: VisitStatus.arrived);
        await openAna(tester);

        await tester.tap(find.text(start));
        await tester.pumpAndSettle();
        expect(gateway.serviceActions.single.kind, 'start');
        expect(gateway.serviceActions.single.lineId, 'linea-ana');
        // Sin alertas no hay nada que confirmar.
        expect(gateway.serviceActions.single.acknowledged, isFalse);
        expect(find.text('10:00 · Carla Rojas'), findsOneWidget);
        expect(find.text('En curso'), findsWidgets);

        await tester.tap(find.text(finish));
        await tester.pumpAndSettle();
        expect(gateway.serviceActions.last.kind, 'finish');
        expect(find.text('Finalizada'), findsWidgets);
        // El servicio, hecho; y la cita, sin pagar, queda por cobrar.
        expect(find.text('Finalizado'), findsOneWidget);
        expect(find.text('Por cobrar'), findsWidgets);
        expect(find.text(finish), findsNothing);
        expect(find.text('No se realiza'), findsNothing);
      },
    );

    testWidgets(
      'con alertas, la profesional las lee y confirma que las ha revisado',
      (tester) async {
        await pumpAgenda(
          tester,
          viewer: carla,
          anaVisit: VisitStatus.arrived,
          setup: (gateway) => gateway.anaAlerts = ['Alergia al látex'],
        );
        await openAna(tester);

        await tester.tap(find.text(start));
        await tester.pumpAndSettle();
        expect(find.text('Antes de empezar'), findsOneWidget);
        expect(find.text('Alergia al látex'), findsOneWidget);
        // Leerlas queda como acceso a su ficha, una sola vez.
        expect(gateway.alertContentReads, 1);

        // Sin marcar la casilla el servicio no empieza.
        await tester.tap(find.text('Iniciar servicio'));
        await tester.pumpAndSettle();
        expect(gateway.serviceActions, isEmpty);

        await tester.tap(find.text('He revisado las alertas'));
        await tester.pump();
        await tester.tap(find.text('Iniciar servicio'));
        await tester.pumpAndSettle();

        expect(gateway.serviceActions.single.acknowledged, isTrue);
        expect(find.text('Antes de empezar'), findsNothing);
        expect(find.text(finish), findsOneWidget);
      },
    );

    testWidgets('con alertas, recepción no las lee: avisa a la profesional', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway.anaAlerts = ['Alergia al látex'],
      );
      await openAna(tester);

      await tester.tap(find.text(start));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Su ficha tiene alertas. Avisa a Carla Rojas antes de empezar.',
        ),
        findsOneWidget,
      );
      expect(find.text('Alergia al látex'), findsNothing);
      expect(gateway.alertContentReads, 0);

      await tester.tap(find.text('La he avisado'));
      await tester.pump();
      await tester.tap(find.text('Iniciar servicio'));
      await tester.pumpAndSettle();
      expect(gateway.serviceActions.single.acknowledged, isTrue);
    });

    testWidgets(
      '«no se realiza» quita un servicio de varios, con su motivo, y la cita sigue',
      (tester) async {
        final freed = <String>[];
        await pumpAgenda(
          tester,
          anaVisit: VisitStatus.arrived,
          onSlotFreed: (appointment, _) => freed.add(appointment.id),
          setup: (gateway) => gateway.anaSecondLine = LineStatus.pending,
        );
        await openAna(tester);
        // Uno en cada servicio.
        expect(find.text('No se realiza'), findsNWidgets(2));

        await tester.tap(find.text('No se realiza').first);
        await tester.pump();
        expect(find.text('¿No se realiza Limpieza facial?'), findsOneWidget);
        expect(
          find.text(
            'Sale del importe de la cita y su hueco queda libre. '
            'Lo demás de la cita sigue.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Sí, no se realiza'));
        await tester.pumpAndSettle();
        expect(gateway.serviceActions, isEmpty);

        await tester.enterText(find.byType(TextField), 'Se encontraba mal');
        await tester.pump();
        await tester.tap(find.text('Sí, no se realiza'));
        await tester.pumpAndSettle();

        expect(gateway.serviceActions.single.kind, 'drop');
        expect(gateway.serviceActions.single.lineId, 'linea-ana');
        expect(gateway.serviceActions.single.reason, 'Se encontraba mal');
        // La cita sigue abierta, con lo que queda; no ha salido del día.
        expect(find.text('No realizado'), findsWidgets);
        expect(find.text('Iniciar · Manicura'), findsOneWidget);
        expect(freed, isEmpty);
        // Lo que queda es ya lo único: para no hacerlo, recepción cancela la cita.
        expect(find.text('No se realiza'), findsNothing);
        expect(find.text('Cancelar'), findsOneWidget);
      },
    );

    testWidgets(
      'con un solo servicio sin empezar, recepción no ve «no se realiza»: cancela',
      (tester) async {
        await pumpAgenda(tester, anaVisit: VisitStatus.arrived);
        await openAna(tester);

        expect(find.text('No se realiza'), findsNothing);
        expect(find.text('Cancelar'), findsOneWidget);
      },
    );

    testWidgets('un servicio ya empezado se puede dejar sin hacer', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.inProgress,
        setup: (gateway) => gateway.anaLine = LineStatus.inProgress,
      );
      await openAna(tester);

      expect(find.text('No se realiza'), findsOneWidget);
      expect(find.text('Cancelar'), findsNothing);
    });

    testWidgets(
      'quien solo atiende deja sin hacer su único servicio, avisada de que la '
      'cita sale de la agenda',
      (tester) async {
        final freed = <String>[];
        await pumpAgenda(
          tester,
          viewer: carla,
          anaVisit: VisitStatus.arrived,
          onSlotFreed: (appointment, _) => freed.add(appointment.id),
        );
        await openAna(tester);
        // No cancela: la visita es cosa de recepción.
        expect(find.text('Cancelar'), findsNothing);

        await tester.tap(find.text('No se realiza'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Es lo único que quedaba y no se ha hecho nada: queda como '
            '«No realizada» y sale de la agenda.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Lo demás de la cita sigue'), findsNothing);
        await tester.enterText(find.byType(TextField), 'Contraindicación');
        await tester.pump();
        await tester.tap(find.text('Sí, no se realiza'));
        await tester.pumpAndSettle();

        expect(gateway.serviceActions.single.kind, 'drop');
        // Sale del día, se dice lo que ha pasado y su hueco se ofrece.
        expect(find.text('Ana Torres'), findsNothing);
        expect(
          find.text('Apuntado: queda como «No realizada».'),
          findsOneWidget,
        );
        expect(freed, [FakeAgendaGateway.anaId]);
      },
    );

    testWidgets('si lo que no se realiza ya está cobrado, avisa de devolverlo', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway
          ..anaPayment = PaymentStatus.paid
          ..anaSecondLine = LineStatus.pending,
      );
      await openAna(tester);

      await tester.tap(find.text('No se realiza').first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Este servicio ya está cobrado. Después hay que devolverlo en Caja.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('cada profesional lleva sus servicios, no los de otra', (
      tester,
    ) async {
      await pumpAgenda(tester, viewer: marta, anaVisit: VisitStatus.arrived);
      await openAna(tester);
      expect(find.text(start), findsNothing);
      expect(find.text('No se realiza'), findsNothing);
    });

    testWidgets('la profesional lleva el suyo, pero no la visita', (
      tester,
    ) async {
      await pumpAgenda(tester, viewer: carla, anaVisit: VisitStatus.arrived);
      await openAna(tester);
      expect(find.text(start), findsOneWidget);
      // Lleva su servicio, pero la visita es cosa de recepción.
      expect(find.text('Cancelar'), findsNothing);
    });

    testWidgets('un servicio con consentimiento no se inicia sin firmarlo', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        viewer: carla,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway.anaConsent = true,
      );
      await openAna(tester);

      expect(find.text(start), findsNothing);
      expect(find.text('10:00 · Carla Rojas'), findsOneWidget);
      expect(find.text('Falta firma'), findsWidgets);
    });

    testWidgets('si aparecen alertas a última hora, lo dice y no empieza', (
      tester,
    ) async {
      // La alerta se anota justo después de comprobar que no tenía ninguna.
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway.alertsAppearOnStart = true,
      );
      await openAna(tester);

      await tester.tap(find.text(start));
      await tester.pumpAndSettle();

      expect(find.textContaining('Pulsa Iniciar otra vez'), findsOneWidget);
      expect(gateway.serviceActions, isEmpty);
    });

    testWidgets(
      'con el consentimiento firmado, su profesional lo inicia con su PIN',
      (tester) async {
        await pumpAgenda(
          tester,
          viewer: carla,
          anaVisit: VisitStatus.arrived,
          setup: (gateway) => gateway
            ..anaConsent = true
            ..anaConsentSigned = true
            ..anaAlerts = ['Alergia al látex'],
        );
        await openAna(tester);

        await tester.tap(find.text(start));
        await tester.pumpAndSettle();
        expect(find.text('Carla, tu PIN'), findsOneWidget);
        expect(find.text('Alergia al látex'), findsOneWidget);

        Future<void> type(String pin) async {
          for (final digit in pin.split('')) {
            await tester.tap(find.text(digit));
            await tester.pump();
          }
        }

        // Sin haber revisado las alertas, el teclado no responde.
        await type('1234');
        await tester.tap(find.text('Iniciar'));
        await tester.pumpAndSettle();
        expect(gateway.pins, isEmpty);

        await tester.tap(find.text('He revisado las alertas'));
        await tester.pump();
        await type('9999');
        await tester.tap(find.text('Iniciar'));
        await tester.pumpAndSettle();
        expect(find.text('PIN incorrecto.'), findsOneWidget);
        expect(gateway.serviceActions, isEmpty);

        // Tras el fallo se teclea de nuevo, sin volver a marcar las alertas.
        await type(FakeAgendaGateway.carlaPin);
        await tester.tap(find.text('Iniciar'));
        await tester.pumpAndSettle();

        expect(gateway.pins, ['9999', FakeAgendaGateway.carlaPin]);
        expect(gateway.serviceActions.single.acknowledged, isTrue);
        expect(find.text('Carla, tu PIN'), findsNothing);
        expect(find.text(finish), findsOneWidget);
      },
    );

    testWidgets('recepción no inicia un servicio con consentimiento', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway
          ..anaConsent = true
          ..anaConsentSigned = true,
      );
      await openAna(tester);

      expect(find.text(start), findsNothing);
      expect(
        find.text('Solo Carla puede iniciar Limpieza facial, con su PIN.'),
        findsOneWidget,
      );
    });

    // Lo firmó el 3 de noviembre para este mismo servicio, y su documento vale un año.
    final cover = ConsentCover(
      documentId: 'doc-laser',
      signedOn: DateTime(2026, 11, 3),
      validUntil: DateTime(2027, 11, 3),
    );

    testWidgets(
      'con su consentimiento vigente de otro día no firma, y recepción lo inicia sin PIN',
      (tester) async {
        await pumpAgenda(
          tester,
          anaVisit: VisitStatus.arrived,
          setup: (gateway) => gateway
            ..anaConsent = true
            ..anaCover = cover,
        );
        await openAna(tester);

        // Se dice que está vigente: nadie se pregunta por qué la tablet no lo pide.
        expect(find.text('Consentimiento · Limpieza facial'), findsOneWidget);
        expect(find.text('Vigente'), findsOneWidget);
        expect(
          find.text('Firmado el 3 nov 2026 · vale hasta el 3 nov 2027'),
          findsOneWidget,
        );
        expect(find.textContaining('Entregar la tablet'), findsNothing);

        // Como un servicio sin consentimiento: lo inicia recepción en su nombre, sin PIN.
        await tester.tap(find.text(start));
        await tester.pumpAndSettle();
        expect(find.textContaining('tu PIN'), findsNothing);
        expect(gateway.pins, isEmpty);
        expect(gateway.serviceActions.single.kind, 'start');
      },
    );

    testWidgets(
      'si algo ha cambiado se le pide firmar de nuevo, y vuelve a ser lo primero',
      (tester) async {
        await pumpAgenda(
          tester,
          anaVisit: VisitStatus.arrived,
          setup: (gateway) => gateway
            ..anaConsent = true
            ..anaCover = cover,
        );
        await openAna(tester);

        await tester.tap(find.text('Pedir que firme de nuevo'));
        await tester.pumpAndSettle();
        // No tiene vuelta atrás: se confirma, y se puede dejar como estaba.
        expect(find.text('¿Pedir que firme de nuevo?'), findsOneWidget);
        await tester.tap(find.text('Volver'));
        await tester.pumpAndSettle();
        expect(gateway.consentAskedAgain, isEmpty);
        expect(find.text('Vigente'), findsOneWidget);

        await tester.tap(find.text('Pedir que firme de nuevo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sí, pedir la firma'));
        await tester.pumpAndSettle();
        expect(gateway.consentAskedAgain, ['linea-ana']);
        expect(find.text('Vigente'), findsNothing);
        expect(find.text('Pedir que firme de nuevo'), findsNothing);
        // Vuelve a faltar su firma: lo siguiente es darle la tablet.
        expect(find.textContaining('Entregar la tablet'), findsOneWidget);
      },
    );

    testWidgets('quien hace el servicio también puede pedirla; otra, no', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        viewer: carla,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway
          ..anaConsent = true
          ..anaCover = cover,
      );
      await openAna(tester);
      expect(find.text('Vigente'), findsOneWidget);
      expect(find.text('Pedir que firme de nuevo'), findsOneWidget);
    });

    testWidgets('a otra profesional se le dice que está vigente, sin más', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        viewer: marta,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway
          ..anaConsent = true
          ..anaCover = cover,
      );
      await openAna(tester);
      expect(find.text('Vigente'), findsOneWidget);
      expect(find.text('Pedir que firme de nuevo'), findsNothing);
    });
  });

  group('antes de pasar a cabina', () {
    const privacy = VisitStep(
      id: 'paso-privacidad',
      kind: VisitStepKind.privacyPolicy,
      actor: VisitStepActor.client,
      status: VisitStepStatus.done,
    );
    const photos = VisitStep(
      id: 'paso-fotos',
      kind: VisitStepKind.photoAuthorization,
      actor: VisitStepActor.client,
      status: VisitStepStatus.pending,
    );
    const consent = VisitStep(
      id: 'paso-consentimiento',
      lineId: 'linea-ana',
      kind: VisitStepKind.consent,
      actor: VisitStepActor.client,
      status: VisitStepStatus.pending,
    );

    testWidgets(
      'al llegar se ven sus pasos y lo siguiente es darle la tablet',
      (tester) async {
        AgendaAppointment? handedOver;
        await pumpAgenda(
          tester,
          anaVisit: VisitStatus.arrived,
          onHandOver: (appointment) => handedOver = appointment,
          setup: (gateway) => gateway
            ..anaConsent = true
            ..anaSteps = [privacy, photos, consent],
        );
        await openAna(tester);

        expect(find.text('ANTES DE EMPEZAR'), findsOneWidget);
        expect(find.text('Política de privacidad'), findsOneWidget);
        expect(find.text('Hecho'), findsOneWidget);
        expect(find.text('Autorización de fotos'), findsOneWidget);
        expect(find.text('Consentimiento · Limpieza facial'), findsOneWidget);
        expect(find.text('La clienta'), findsNWidgets(2));

        await tester.tap(find.text('Entregar la tablet a Ana'));
        expect(handedOver?.id, FakeAgendaGateway.anaId);
      },
    );

    testWidgets('sin nada pendiente de la clienta no se ofrece la tablet', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway.anaSteps = [privacy],
      );
      await openAna(tester);

      expect(find.text('Política de privacidad'), findsOneWidget);
      expect(find.textContaining('Entregar la tablet'), findsNothing);
      expect(find.text('Omitir un paso'), findsNothing);
    });

    testWidgets('un paso se omite con su motivo; el consentimiento, nunca', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway
          ..anaConsent = true
          ..anaSteps = [privacy, photos, consent],
      );
      await openAna(tester);

      await tester.tap(find.text('Omitir un paso'));
      await tester.pumpAndSettle();
      expect(find.text('¿Qué paso se omite?'), findsOneWidget);
      // Solo se puede omitir uno: ya viene elegido, y el consentimiento no se ofrece.
      expect(find.text('Consentimiento · Limpieza facial'), findsOneWidget);

      // Sin motivo no se omite.
      await tester.tap(find.text('Omitir el paso'));
      await tester.pumpAndSettle();
      expect(gateway.skipped, isEmpty);

      await tester.tap(find.text('La clienta no quiso fotos'));
      await tester.pump();
      await tester.tap(find.text('Omitir el paso'));
      await tester.pumpAndSettle();

      expect(gateway.skipped.single.stepId, 'paso-fotos');
      expect(gateway.skipped.single.reasonId, 'no-quiso');
      expect(gateway.skipped.single.reasonText, isNull);
      expect(find.text('Omitido'), findsOneWidget);
      expect(find.text('¿Qué paso se omite?'), findsNothing);
    });

    testWidgets(
      'sin el cuestionario de salud el servicio no se inicia, hasta que responda o se omita',
      (tester) async {
        const questionnaire = VisitStep(
          id: 'paso-cuestionario',
          kind: VisitStepKind.healthQuestionnaire,
          actor: VisitStepActor.client,
          status: VisitStepStatus.pending,
        );
        await pumpAgenda(
          tester,
          anaVisit: VisitStatus.arrived,
          setup: (gateway) => gateway.anaSteps = [questionnaire],
        );
        await openAna(tester);

        // Lo primero es darle la tablet. Iniciar no se ofrece, y se dice por qué: que no
        // parezca que falta el botón.
        expect(find.textContaining('Entregar la tablet'), findsOneWidget);
        expect(find.text('Iniciar · Limpieza facial'), findsNothing);
        expect(
          find.textContaining(
            'no se inicia hasta que responda el cuestionario de salud',
          ),
          findsOneWidget,
        );

        // Omitido con su motivo, que queda apuntado, ya se puede iniciar.
        await tester.tap(find.text('Omitir un paso'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Hoy no se le pide');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Omitir el paso'));
        await tester.pumpAndSettle();
        expect(gateway.skipped.single.stepId, 'paso-cuestionario');
        expect(gateway.skipped.single.reasonText, 'Hoy no se le pide');
        expect(find.text('Iniciar · Limpieza facial'), findsOneWidget);
        expect(find.textContaining('no se inicia hasta'), findsNothing);
      },
    );

    testWidgets('un paso también se omite con un motivo escrito', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway.anaSteps = [photos],
      );
      await openAna(tester);

      await tester.tap(find.text('Omitir un paso'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Tiene prisa hoy');
      await tester.pump();
      await tester.tap(find.text('Omitir el paso'));
      await tester.pumpAndSettle();

      expect(gateway.skipped.single.reasonId, isNull);
      expect(gateway.skipped.single.reasonText, 'Tiene prisa hoy');
    });

    testWidgets('con el teclado en pantalla el panel no se descuadra', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway
          ..anaConsent = true
          ..anaSteps = [privacy, photos, consent],
      );
      await openAna(tester);
      // El teclado ocupa casi la mitad de la tablet. Un descuadre haría fallar el test.
      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      // Lo que queda bajo el teclado se alcanza deslizando el panel.
      await tester.ensureVisible(find.text('Omitir un paso'));
      await tester.tap(find.text('Omitir un paso'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Tiene prisa hoy');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Omitir el paso'));
      await tester.tap(find.text('Omitir el paso'));
      await tester.pumpAndSettle();
      expect(gateway.skipped.single.reasonText, 'Tiene prisa hoy');

      // La pregunta más alta del panel: las dos respuestas, el motivo y los botones.
      await tester.ensureVisible(find.text('Cancelar'));
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Se registró por error'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Se encontraba mal');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    const notes = VisitStep(
      id: 'paso-notas',
      lineId: 'linea-ana',
      kind: VisitStepKind.sessionNotes,
      actor: VisitStepActor.professional,
      status: VisitStepStatus.pending,
    );

    testWidgets('quien puede escribir las notas finaliza desde su pantalla', (
      tester,
    ) async {
      AppointmentService? noted;
      await pumpAgenda(
        tester,
        viewer: carla,
        anaVisit: VisitStatus.inProgress,
        onSession: (_, service) => noted = service,
        setup: (gateway) => gateway
          ..anaLine = LineStatus.inProgress
          ..anaSteps = [notes],
      );
      await openAna(tester);

      await tester.tap(find.text('Finalizar · Limpieza facial'));
      await tester.pumpAndSettle();

      // No se finaliza a ciegas: se abre la pantalla de notas, que es quien lo hace.
      expect(noted?.lineId, 'linea-ana');
      expect(gateway.serviceActions, isEmpty);
    });

    testWidgets('recepción finaliza sin notas: quedan para su profesional', (
      tester,
    ) async {
      var opened = 0;
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.inProgress,
        onSession: (_, _) => opened++,
        setup: (gateway) => gateway
          ..anaLine = LineStatus.inProgress
          ..anaSteps = [notes],
      );
      await openAna(tester);

      await tester.tap(find.text('Finalizar · Limpieza facial'));
      await tester.pumpAndSettle();

      expect(opened, 0);
      expect(gateway.serviceActions.single.kind, 'finish');
    });

    testWidgets('las notas que quedaron pendientes se escriben después', (
      tester,
    ) async {
      AppointmentService? noted;
      await pumpAgenda(
        tester,
        viewer: carla,
        anaVisit: VisitStatus.completed,
        onSession: (_, service) => noted = service,
        setup: (gateway) => gateway
          ..anaLine = LineStatus.completed
          ..anaSteps = [notes],
      );
      await openAna(tester);

      // La visita ya acabó: no hay tablet que entregar ni pasos que omitir.
      expect(find.textContaining('Entregar la tablet'), findsNothing);
      expect(find.text('Omitir un paso'), findsNothing);
      await tester.tap(find.text('Escribir las notas'));
      expect(noted?.status, LineStatus.completed);
    });

    testWidgets(
      'las notas de una cita de otro día se escriben entrando a ella',
      (tester) async {
        // «Mi día» ya no las recuerda: quien quiera escribirlas va al día de la cita.
        AppointmentService? noted;
        await pumpAgenda(
          tester,
          viewer: carla,
          anaVisit: VisitStatus.completed,
          onSession: (_, service) => noted = service,
          setup: (gateway) => gateway
            ..anaLine = LineStatus.completed
            ..anaSteps = [notes],
        );
        await tester.tap(find.byTooltip('Día anterior'));
        await tester.pumpAndSettle();
        expect(gateway.loadedDays.last, DateTime.utc(2026, 11, 17));
        await openAna(tester);

        await tester.tap(find.text('Escribir las notas'));
        expect(noted?.lineId, 'linea-ana');
      },
    );

    testWidgets('las notas de otra profesional no se ofrecen', (tester) async {
      await pumpAgenda(
        tester,
        viewer: marta,
        anaVisit: VisitStatus.completed,
        setup: (gateway) => gateway
          ..anaLine = LineStatus.completed
          ..anaSteps = [notes],
      );
      await openAna(tester);

      expect(find.text('Escribir las notas'), findsNothing);
    });
    testWidgets('las fotos de antes se abren desde el panel', (tester) async {
      const photosBefore = VisitStep(
        id: 'paso-fotos-antes',
        lineId: 'linea-ana',
        kind: VisitStepKind.photosBefore,
        actor: VisitStepActor.professional,
        status: VisitStepStatus.pending,
      );
      final asked = <SessionTask>[];
      await pumpAgenda(
        tester,
        viewer: carla,
        anaVisit: VisitStatus.arrived,
        onSession: (task, service) {
          expect(service.lineId, 'linea-ana');
          asked.add(task);
        },
        setup: (gateway) => gateway
          ..anaConsent = true
          ..anaSteps = [consent, photosBefore],
      );
      await openAna(tester);

      await tester.tap(find.text('Fotos de antes'));
      expect(asked, [SessionTask.photosBefore]);
    });

    testWidgets('si a su ficha le faltan datos, recepción los completa', (
      tester,
    ) async {
      const data = VisitStep(
        id: 'paso-datos',
        kind: VisitStepKind.registrationData,
        actor: VisitStepActor.frontDesk,
        status: VisitStepStatus.pending,
      );
      final asked = <String>[];
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        onCompleteData: (appointment) => asked.add(appointment.id),
        setup: (gateway) => gateway.anaSteps = [data],
      );
      await openAna(tester);

      await tester.tap(find.text('Completar sus datos'));
      expect(asked, [FakeAgendaGateway.anaId]);

      // Guardados sus datos, el marco de la app da el paso por hecho y el botón se va.
      await tester.runAsync(
        () =>
            ProviderScope.containerOf(tester.element(find.byType(AgendaScreen)))
                .read(agendaControllerProvider.notifier)
                .completeRegistration(FakeAgendaGateway.anaId),
      );
      await tester.pumpAndSettle();
      expect(gateway.registrationsCompleted, [FakeAgendaGateway.anaId]);
      expect(find.text('Completar sus datos'), findsNothing);
    });

    testWidgets(
      'sin sus datos no se le da la tablet: lo primero es completarlos',
      (tester) async {
        const data = VisitStep(
          id: 'paso-datos',
          kind: VisitStepKind.registrationData,
          actor: VisitStepActor.frontDesk,
          status: VisitStepStatus.pending,
        );
        const privacy = VisitStep(
          id: 'paso-privacidad',
          kind: VisitStepKind.privacyPolicy,
          actor: VisitStepActor.client,
          status: VisitStepStatus.pending,
        );
        await pumpAgenda(
          tester,
          anaVisit: VisitStatus.arrived,
          setup: (gateway) => gateway.anaSteps = [data, privacy],
        );
        await openAna(tester);

        // Le toca firmar, pero con la ficha incompleta la firma no entraría.
        expect(find.textContaining('Entregar la tablet'), findsNothing);
        expect(
          find.text(
            'Antes de que firme, completa su documento y su fecha de nacimiento.',
          ),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(FilledButton, 'Completar sus datos'),
          findsOneWidget,
        );
      },
    );

    testWidgets('desde que llega se le puede cobrar sin salir de la cita', (
      tester,
    ) async {
      final asked = <String>[];
      await pumpAgenda(
        tester,
        onCharge: (appointment) => asked.add(appointment.id),
      );
      await openAna(tester);
      // Aún no ha llegado: no hay nada que cobrar.
      expect(find.text('Cobrar'), findsNothing);

      await tester.tap(find.text('Ha llegado'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar'));
      expect(asked, [FakeAgendaGateway.anaId]);
    });

    testWidgets('si la cita espera su adelanto, lo primero es cobrarlo', (
      tester,
    ) async {
      final asked = <AgendaAppointment>[];
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.pendingDeposit,
        onCharge: asked.add,
      );
      await openAna(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Cobrar el adelanto'));
      expect(asked.single.id, FakeAgendaGateway.anaId);
      expect(asked.single.awaitsDeposit, isTrue);
      // Lo que se cobra ahora es el adelanto, no la cita.
      expect(find.text('Cobrar'), findsNothing);
    });

    testWidgets('acabada la visita, cobrar es lo que queda', (tester) async {
      final asked = <String>[];
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.completed,
        onCharge: (appointment) => asked.add(appointment.id),
      );
      await openAna(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Cobrar'));
      expect(asked, [FakeAgendaGateway.anaId]);
    });

    testWidgets('quien no lleva la caja no ve cómo cobrar', (tester) async {
      await pumpAgenda(tester, anaVisit: VisitStatus.completed);
      await openAna(tester);

      expect(find.text('Cobrar'), findsNothing);
    });

    testWidgets(
      'con la visita terminada, lo que faltó se dice que no se hizo',
      (tester) async {
        await pumpAgenda(
          tester,
          viewer: reception,
          anaVisit: VisitStatus.completed,
          setup: (gateway) => gateway
            ..anaLine = LineStatus.completed
            ..anaSteps = const [
              VisitStep(
                id: 'paso-cuestionario',
                kind: VisitStepKind.healthQuestionnaire,
                actor: VisitStepActor.client,
                status: VisitStepStatus.pending,
              ),
            ],
        );
        await openAna(tester);

        // Ya no es algo que hacer «antes de empezar», ni depende de nadie.
        expect(find.text('ANTES DE EMPEZAR'), findsNothing);
        expect(find.text('LO DE ANTES DE EMPEZAR'), findsOneWidget);
        expect(find.text('No se hizo'), findsOneWidget);
      },
    );

    group('los datos que le faltan a la clienta', () {
      const data = VisitStep(
        id: 'paso-datos',
        kind: VisitStepKind.registrationData,
        actor: VisitStepActor.frontDesk,
        status: VisitStepStatus.pending,
      );

      testWidgets('los completa quien la atiende', (tester) async {
        // Sin nadie en recepción, si no pudiera no seguiría.
        await pumpAgenda(
          tester,
          viewer: carla,
          anaVisit: VisitStatus.arrived,
          setup: (gateway) => gateway.anaSteps = [data],
        );
        await openAna(tester);

        expect(find.text('Completar sus datos'), findsOneWidget);
      });

      testWidgets('otra profesional, que solo mira la cita, no', (
        tester,
      ) async {
        await pumpAgenda(
          tester,
          viewer: marta,
          anaVisit: VisitStatus.arrived,
          setup: (gateway) => gateway.anaSteps = [data],
        );
        await openAna(tester);

        expect(find.text('Completar sus datos'), findsNothing);
        // Se le dice quién lo hace.
        expect(
          find.textContaining('Lo hace recepción o quien la atiende'),
          findsOneWidget,
        );
      });
    });

    testWidgets('las fotos no se ofrecen hasta que la clienta las autoriza', (
      tester,
    ) async {
      const photosBefore = VisitStep(
        id: 'paso-fotos-antes',
        lineId: 'linea-ana',
        kind: VisitStepKind.photosBefore,
        actor: VisitStepActor.professional,
        status: VisitStepStatus.pending,
      );
      await pumpAgenda(
        tester,
        viewer: carla,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway
          ..anaConsent = true
          ..anaSteps = [photos, photosBefore],
      );
      await openAna(tester);

      expect(find.text('Autorización de fotos'), findsOneWidget);
      expect(find.text('Fotos de antes'), findsNothing);
    });

    testWidgets('solo con las fotos de después pendientes también se cierra', (
      tester,
    ) async {
      const photosAfter = VisitStep(
        id: 'paso-fotos-despues',
        lineId: 'linea-ana',
        kind: VisitStepKind.photosAfter,
        actor: VisitStepActor.professional,
        status: VisitStepStatus.pending,
      );
      SessionTask? asked;
      await pumpAgenda(
        tester,
        viewer: carla,
        anaVisit: VisitStatus.inProgress,
        onSession: (task, _) => asked = task,
        setup: (gateway) => gateway
          ..anaLine = LineStatus.inProgress
          ..anaSteps = [photosAfter],
      );
      await openAna(tester);

      await tester.tap(find.text('Finalizar · Limpieza facial'));
      await tester.pumpAndSettle();
      expect(asked, SessionTask.close);
      expect(gateway.serviceActions, isEmpty);
    });

    testWidgets('quien no escribe en la ficha no ve las fotos', (tester) async {
      const photosBefore = VisitStep(
        id: 'paso-fotos-antes',
        lineId: 'linea-ana',
        kind: VisitStepKind.photosBefore,
        actor: VisitStepActor.professional,
        status: VisitStepStatus.pending,
      );
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway
          ..anaConsent = true
          ..anaSteps = [consent, photosBefore],
      );
      await openAna(tester);

      // Recepción no tiene permiso clínico: ve los pasos, pero no las fotos.
      expect(find.text('ANTES DE EMPEZAR'), findsOneWidget);
      expect(find.text('Fotos de antes'), findsNothing);
    });
    testWidgets('una clienta de paso no tiene pasos ni tablet', (tester) async {
      await pumpAgenda(tester);
      await tester.tap(find.text('Clienta de paso'));
      await tester.pumpAndSettle();

      expect(find.text('ANTES DE EMPEZAR'), findsNothing);
      expect(find.textContaining('Entregar la tablet'), findsNothing);
    });
  });

  group('detalle de la cita', () {
    testWidgets('al tocar una cita se ve entera y recepción marca la llegada', (
      tester,
    ) async {
      await pumpAgenda(tester);

      // En la rejilla no hay etiquetas: no caben sin ensuciarla.
      expect(find.text('Sensible al dolor'), findsNothing);
      await openAna(tester);
      expect(find.text('+51987654321'), findsOneWidget);
      // En el detalle sí: es lo que quien la atiende lee antes de empezar.
      expect(find.text('Sensible al dolor'), findsOneWidget);
      expect(find.text('VIP'), findsOneWidget);
      expect(find.text('MIÉRCOLES, 18 DE NOVIEMBRE'), findsOneWidget);
      expect(find.text('De 10:00 a 11:00'), findsOneWidget);
      expect(find.text('10:00 · Carla Rojas'), findsOneWidget);
      expect(find.textContaining('90.00'), findsNWidgets(2));
      expect(find.text('Sin pagar'), findsOneWidget);
      // Ya está confirmada: no se ofrece confirmarla otra vez.
      expect(find.text('Confirmar'), findsNothing);

      await tester.tap(find.text('Ha llegado'));
      await tester.pumpAndSettle();

      expect(gateway.actions.single.action, VisitAction.arrive);
      expect(gateway.actions.single.id, FakeAgendaGateway.anaId);
      // El panel sigue abierto y enseña cómo ha quedado. Mientras no empiece ningún
      // servicio, la visita entera se puede seguir cancelando.
      expect(find.text('Llegó'), findsNWidgets(2));
      expect(find.text('Ha llegado'), findsNothing);
      expect(find.text('Cancelar'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar el detalle'));
      await tester.pumpAndSettle();
      expect(find.text('+51987654321'), findsNothing);
    });

    testWidgets('una cita reservada se confirma con un toque', (tester) async {
      await pumpAgenda(tester, anaVisit: VisitStatus.booked);
      await openAna(tester);

      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(gateway.actions.single.action, VisitAction.confirm);
      expect(find.text('Confirmada'), findsNWidgets(2));
      expect(find.text('Confirmar'), findsNothing);

      // Confirmada por error: se deshace, y vuelve a poder confirmarse.
      await tester.tap(find.text('Quitar confirmación'));
      await tester.pumpAndSettle();
      expect(gateway.actions.last.action, VisitAction.unconfirm);
      expect(find.text('Quitar confirmación'), findsNothing);
      expect(find.text('Confirmar'), findsOneWidget);
    });

    testWidgets('marcada como llegada por error, se deshace', (tester) async {
      await pumpAgenda(tester, anaVisit: VisitStatus.arrived);
      await openAna(tester);
      // Con cita o sin ella, el botón para no hacerla es el mismo.
      expect(find.text('Cancelar'), findsOneWidget);
      expect(find.text('Cancelar la atención'), findsNothing);

      await tester.tap(find.text('Deshacer la llegada'));
      await tester.pumpAndSettle();

      expect(gateway.actions.single.action, VisitAction.undoArrival);
      // Vuelve a como estaba: se puede marcar que llega, o cancelar.
      expect(find.text('Ha llegado'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      expect(find.text('Deshacer la llegada'), findsNothing);
    });

    testWidgets('una atención sin cita se cancela, sin contar como falta', (
      tester,
    ) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway.anaWalkIn = true,
      );
      await openAna(tester);
      // No tiene un antes al que volver, ni un botón aparte: es el mismo «Cancelar».
      expect(find.text('Deshacer la llegada'), findsNothing);
      expect(find.text('Cancelar la atención'), findsNothing);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('¿Cancelar esta atención?'), findsOneWidget);
      expect(find.text('Se va sin hacerse nada'), findsOneWidget);
      await tester.tap(find.text('Se registró por error'));
      await tester.pump();
      // Lo que quita el centro lleva siempre su motivo.
      await tester.tap(find.text('Sí, cancelar la atención'));
      await tester.pumpAndSettle();
      expect(gateway.actions, isEmpty);

      await tester.enterText(find.byType(TextField), 'No era para hoy');
      await tester.pump();
      await tester.tap(find.text('Sí, cancelar la atención'));
      await tester.pumpAndSettle();

      expect(gateway.actions.single.action, VisitAction.cancelByCenter);
      expect(gateway.actions.single.reason, 'No era para hoy');
      expect(
        find.text('Cita cancelada: no cuenta como falta.'),
        findsOneWidget,
      );
    });

    testWidgets('si ya está en el centro y se va sin hacerse nada, la visita queda como no '
        'realizada: se ve su adelanto y se ofrece su hueco', (tester) async {
      final left = <(String, VisitOutcome)>[];
      final freed = <String>[];
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        onDepositLeft: (appointment, outcome) =>
            left.add((appointment.id, outcome)),
        onSlotFreed: (appointment, _) => freed.add(appointment.id),
        setup: (gateway) => gateway
          ..anaPayment = PaymentStatus.depositPaid
          ..anaSecondLine = LineStatus.pending,
      );
      await openAna(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('¿Cancelar esta cita?'), findsOneWidget);
      expect(
        find.text(
          'Queda en su ficha como «No realizada», con el motivo. '
          'No cuenta como falta.',
        ),
        findsOneWidget,
      );
      // Viene marcada, pero sin motivo no se puede.
      await tester.tap(find.text('Sí, cancelar la cita'));
      await tester.pumpAndSettle();
      expect(gateway.actions, isEmpty);

      await tester.enterText(find.byType(TextField), 'Tenía prisa');
      await tester.pump();
      await tester.tap(find.text('Sí, cancelar la cita'));
      await tester.pumpAndSettle();

      // Un solo motivo para toda la visita, aunque tuviera dos servicios.
      expect(gateway.actions.single.action, VisitAction.leaveUnserved);
      expect(gateway.actions.single.reason, 'Tenía prisa');
      expect(gateway.serviceActions, isEmpty);
      expect(find.text('Ana Torres'), findsNothing);
      expect(find.text('Apuntado: queda como «No realizada».'), findsOneWidget);
      expect(left, [(FakeAgendaGateway.anaId, VisitOutcome.notPerformed)]);
      expect(freed, [FakeAgendaGateway.anaId]);
    });

    testWidgets('ya cobrada y sin empezar, solo cabe que se vaya sin hacerse nada, y avisa '
        'de devolver el dinero', (tester) async {
      await pumpAgenda(
        tester,
        anaVisit: VisitStatus.arrived,
        setup: (gateway) => gateway.anaPayment = PaymentStatus.paid,
      );
      await openAna(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Se va sin hacerse nada'), findsOneWidget);
      expect(find.text('Se registró por error'), findsNothing);
      expect(
        find.text(
          'Ya está cobrada. Después hay que devolver el dinero en Caja.',
        ),
        findsOneWidget,
      );
    });

    for (final walkIn in [false, true]) {
      testWidgets(
        'empezado un servicio, ni se cancela ni se deshace la llegada '
        '(${walkIn ? 'sin cita' : 'con cita'})',
        (tester) async {
          await pumpAgenda(
            tester,
            anaVisit: VisitStatus.inProgress,
            setup: (gateway) => gateway
              ..anaWalkIn = walkIn
              ..anaLine = LineStatus.inProgress,
          );
          await openAna(tester);
          expect(find.text('Deshacer la llegada'), findsNothing);
          expect(find.text('Cancelar'), findsNothing);
        },
      );
    }

    testWidgets('al cancelar una cita con el adelanto pagado se avisa de él', (
      tester,
    ) async {
      final left = <(String, VisitOutcome)>[];
      await pumpAgenda(
        tester,
        onDepositLeft: (appointment, outcome) =>
            left.add((appointment.id, outcome)),
        setup: (gateway) => gateway.anaPayment = PaymentStatus.depositPaid,
      );
      await openAna(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sí, cancelar la cita'));
      await tester.pumpAndSettle();

      // Y se dice por qué no se hace, que es lo primero que preguntará la caja.
      expect(left, [(FakeAgendaGateway.anaId, VisitOutcome.cancelledOnTime)]);
    });

    testWidgets('al cancelar una cita se avisa del hueco que deja', (
      tester,
    ) async {
      final freed = <(String, DateTime)>[];
      await pumpAgenda(
        tester,
        onSlotFreed: (appointment, day) => freed.add((appointment.id, day)),
      );
      await openAna(tester);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sí, cancelar la cita'));
      await tester.pumpAndSettle();

      expect(freed.single.$1, FakeAgendaGateway.anaId);
      expect(freed.single.$2, gateway.moment.day);
    });

    testWidgets('al cancelar una cita sin adelanto no hay nada que avisar', (
      tester,
    ) async {
      final left = <String>[];
      await pumpAgenda(
        tester,
        onDepositLeft: (appointment, _) => left.add(appointment.id),
      );
      await openAna(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sí, cancelar la cita'));
      await tester.pumpAndSettle();

      expect(left, isEmpty);
    });

    testWidgets('cancelar pide confirmación y avisa si cuenta como falta', (
      tester,
    ) async {
      await pumpAgenda(tester);
      gateway.cancelsLate = true;
      await openAna(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      expect(find.text('¿Cancelar esta cita?'), findsOneWidget);
      // Pregunta qué ha pasado, y ya dice lo que implica: su cita era a las 10:00 y
      // son las 10:40.
      expect(find.text('La clienta ha cancelado'), findsOneWidget);
      expect(
        find.text('Avisa con menos de 24 horas: cuenta como falta.'),
        findsOneWidget,
      );
      expect(find.text('Es cosa del centro o un error'), findsOneWidget);
      expect(find.text('Motivo, si lo ha dicho'), findsOneWidget);
      expect(gateway.actions, isEmpty);

      // Se puede volver atrás sin cancelar nada.
      await tester.tap(find.text('Volver'));
      await tester.pump();
      expect(find.text('Ha llegado'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Está enferma');
      await tester.tap(find.text('Sí, cancelar la cita'));
      await tester.pumpAndSettle();

      expect(gateway.actions.single.action, VisitAction.cancelByClient);
      expect(gateway.actions.single.reason, 'Está enferma');
      // La cita sale de la agenda, su panel se cierra y se dice lo que ha pasado.
      expect(find.text('Ana Torres'), findsNothing);
      expect(
        find.text('Cita cancelada fuera de plazo: cuenta como falta.'),
        findsOneWidget,
      );
    });

    testWidgets('si avisa con tiempo, dice que no cuenta como falta', (
      tester,
    ) async {
      // El centro pide dos horas; la cita de mañana es a las 10:00.
      await pumpAgenda(tester, setup: (gateway) => gateway.lateNoticeHours = 2);
      await tester.tap(find.byTooltip('Día siguiente'));
      await tester.pumpAndSettle();
      await openAna(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      expect(
        find.text('Avisa a tiempo: no cuenta como falta.'),
        findsOneWidget,
      );
      // Sin motivo también vale: puede no haberlo dicho.
      await tester.tap(find.text('Sí, cancelar la cita'));
      await tester.pumpAndSettle();

      expect(gateway.actions.single.action, VisitAction.cancelByClient);
      expect(gateway.actions.single.reason, isNull);
      expect(find.text('Cita cancelada.'), findsOneWidget);
    });

    testWidgets(
      'si la cancela el centro, pide el motivo y no cuenta como falta',
      (tester) async {
        final freed = <String>[];
        await pumpAgenda(
          tester,
          onSlotFreed: (appointment, _) => freed.add(appointment.id),
        );
        await openAna(tester);

        await tester.tap(find.text('Cancelar'));
        await tester.pump();
        await tester.tap(find.text('Es cosa del centro o un error'));
        await tester.pump();
        expect(find.text('Motivo, si lo ha dicho'), findsNothing);
        expect(find.text('Motivo'), findsOneWidget);
        await tester.tap(find.text('Sí, cancelar la cita'));
        await tester.pumpAndSettle();
        expect(gateway.actions, isEmpty);

        await tester.enterText(find.byType(TextField), 'Marta está enferma');
        await tester.pump();
        await tester.tap(find.text('Sí, cancelar la cita'));
        await tester.pumpAndSettle();

        expect(gateway.actions.single.action, VisitAction.cancelByCenter);
        expect(gateway.actions.single.reason, 'Marta está enferma');
        expect(find.text('Ana Torres'), findsNothing);
        expect(
          find.text('Cita cancelada: no cuenta como falta.'),
          findsOneWidget,
        );
        expect(freed, [FakeAgendaGateway.anaId]);
      },
    );

    testWidgets('si no se presenta se apunta, con confirmación', (
      tester,
    ) async {
      await pumpAgenda(tester);
      await openAna(tester);

      await tester.tap(find.text('No se ha presentado'));
      await tester.pump();
      expect(
        find.text('Su hueco queda libre y se le apunta una falta.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Sí, no se ha presentado'));
      await tester.pumpAndSettle();

      expect(gateway.actions.single.action, VisitAction.noShow);
      expect(find.text('Ana Torres'), findsNothing);
      expect(find.text('Apuntado: no se ha presentado.'), findsOneWidget);
    });

    testWidgets(
      'la que espera su adelanto no puede llegar, pero sí cancelarse',
      (tester) async {
        await pumpAgenda(tester, anaVisit: VisitStatus.pendingDeposit);
        await openAna(tester);

        expect(find.textContaining('Falta el adelanto de'), findsOneWidget);
        expect(find.text('Ha llegado'), findsNothing);
        expect(find.text('No se ha presentado'), findsNothing);
        expect(find.text('Cancelar'), findsOneWidget);
      },
    );

    testWidgets('si otra tablet ya la cambió, lo dice y enseña cómo está', (
      tester,
    ) async {
      await pumpAgenda(tester);
      await openAna(tester);
      // Otra tablet marca la llegada justo antes.
      gateway
        ..anaVisit = VisitStatus.arrived
        ..actionFailure = const AgendaFailure(AgendaFailureReason.outdated);

      await tester.tap(find.text('Ha llegado'));
      await tester.pumpAndSettle();

      expect(
        find.text('Esta cita ha cambiado desde otra tablet. Así está ahora.'),
        findsOneWidget,
      );
      expect(find.text('Llegó'), findsNWidgets(2));
      expect(find.text('Ha llegado'), findsNothing);
    });

    testWidgets('«Mover» abre el cambio de hora con la cita que se ve', (
      tester,
    ) async {
      AgendaAppointment? moved;
      DateTime? movedDay;
      await pumpAgenda(
        tester,
        onMove: (appointment, day) {
          moved = appointment;
          movedDay = day;
        },
      );
      await openAna(tester);

      await tester.tap(find.text('Cambiar'));

      expect(moved?.id, FakeAgendaGateway.anaId);
      expect(moved?.services.single.professionalId, 'carla');
      expect(movedDay, wednesday);
    });

    testWidgets('con permiso de agenda una profesional mueve, y nada más', (
      tester,
    ) async {
      await pumpAgenda(tester, viewer: marta, onMove: (_, _) {});
      await openAna(tester);

      expect(find.text('Cambiar'), findsOneWidget);
      expect(find.text('Ha llegado'), findsNothing);
      expect(find.text('Cancelar'), findsNothing);
    });

    testWidgets('una cita con un servicio ya empezado no se mueve', (
      tester,
    ) async {
      await pumpAgenda(tester, onMove: (_, _) {});
      await tester.tap(find.text('Clienta de paso'));
      await tester.pumpAndSettle();

      expect(find.text('10:30 · Marta Díaz'), findsOneWidget);
      expect(find.text('En curso'), findsWidgets);
      expect(find.text('Cambiar'), findsNothing);
    });

    testWidgets('una profesional ve el detalle, pero no lleva la visita', (
      tester,
    ) async {
      await pumpAgenda(tester, viewer: marta);
      await openAna(tester);

      expect(find.text('De 10:00 a 11:00'), findsOneWidget);
      expect(find.text('Ha llegado'), findsNothing);
      expect(find.text('Cancelar'), findsNothing);
      expect(find.text('No se ha presentado'), findsNothing);
    });
  });

  testWidgets('«Nueva cita» solo está para quien puede reservar', (
    tester,
  ) async {
    await pumpAgenda(tester);
    expect(find.text('Nueva cita'), findsNothing);
    expect(find.text('Atender ahora'), findsNothing);

    var opened = 0;
    await pumpAgenda(tester, onNewAppointment: () => opened++);
    await tester.tap(find.text('Nueva cita'));
    expect(opened, 1);
    // Quien puede reservar puede atender a quien llega sin cita.
    await tester.tap(find.text('Atender ahora'));
    expect(opened, 2);
  });

  testWidgets(
    'pinta el día de hoy por profesional, con sus citas y su estado',
    (tester) async {
      await pumpAgenda(tester);

      expect(find.text('miércoles, 18 de noviembre'), findsOneWidget);
      expect(find.text('Carla Rojas'), findsOneWidget);
      expect(find.text('Marta Díaz'), findsOneWidget);
      expect(find.text('1 servicio'), findsNWidgets(2));

      expect(find.text('Ana Torres'), findsOneWidget);
      expect(find.text('Limpieza facial'), findsOneWidget);
      expect(find.text('Confirmada'), findsOneWidget);

      expect(find.text('Clienta de paso'), findsOneWidget);
      expect(find.text('En curso'), findsOneWidget);
      expect(find.text('Formación'), findsOneWidget);

      // La hora actual de la sede, sobre la rejilla.
      expect(find.text('10:40'), findsOneWidget);
      // Estando en hoy no hace falta el botón para volver.
      expect(find.text('Hoy'), findsNothing);
    },
  );

  testWidgets('se pasa al día siguiente y se vuelve a hoy', (tester) async {
    await pumpAgenda(tester);

    await tester.tap(find.byTooltip('Día siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('jueves, 19 de noviembre'), findsOneWidget);
    // En otro día no se marca la hora actual.
    expect(find.text('10:40'), findsNothing);

    await tester.tap(find.text('Hoy'));
    await tester.pumpAndSettle();
    expect(find.text('miércoles, 18 de noviembre'), findsOneWidget);
  });

  testWidgets('una cita creada en otra tablet aparece sin tocar nada', (
    tester,
  ) async {
    await pumpAgenda(tester);
    // Primera consulta de cambios: solo fija desde dónde seguir preguntando.
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Lucero Vega'), findsNothing);

    gateway
      ..changedElsewhere = true
      ..extraEntries.add(
        const AgendaEntry(
          appointmentId: 'cita-nueva',
          lineId: 'linea-nueva',
          span: MinuteSpan(13 * 60, 14 * 60),
          serviceName: 'Manicura',
          clientName: 'Lucero Vega',
          state: AgendaEntryState.booked,
        ),
      );
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    expect(find.text('Lucero Vega'), findsOneWidget);
  });

  testWidgets('si no se puede cargar lo dice y deja reintentar', (
    tester,
  ) async {
    await pumpAgenda(
      tester,
      failure: const AgendaFailure(AgendaFailureReason.unreachable),
    );
    expect(
      find.text(
        'No hay conexión con el servidor. Comprueba el wifi e inténtalo de nuevo.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Carla Rojas'), findsOneWidget);
  });
}
