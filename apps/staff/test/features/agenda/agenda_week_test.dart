import 'package:embed_api/embed_api.dart' as dto;
import 'package:embed_shared/api/no_retry.dart';
import 'package:embed_staff/features/agenda/application/agenda_ports.dart';
import 'package:embed_staff/features/agenda/data/agenda_day_assembler.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_viewer.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_week.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:embed_staff/features/agenda/presentation/agenda_screen.dart';
import 'package:embed_staff/features/agenda/presentation/widgets/week_grid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../support/app_harness.dart';
import 'support/agenda_fakes.dart';

/// La vista de la semana: cómo se compone, cómo se reparte lo que da la API entre sus
/// días, y su pantalla con un servidor de mentira. Es la semana del miércoles 18 de
/// noviembre de 2026, que empieza el lunes 16.
void main() {
  setUpAll(loadAppFonts);
  tz_data.initializeTimeZones();

  final monday = DateTime.utc(2026, 11, 16);

  group('la semana', () {
    test('empieza en lunes, sea cual sea el día por el que se pregunte', () {
      expect(AgendaWeek.mondayOf(wednesday), monday);
      expect(AgendaWeek.mondayOf(monday), monday);
      // El domingo es el último día de su semana, no el primero de la siguiente.
      expect(AgendaWeek.mondayOf(DateTime.utc(2026, 11, 22)), monday);
      // Y no se rompe al cambiar de mes.
      expect(
        AgendaWeek.mondayOf(DateTime.utc(2026, 12, 2)),
        DateTime.utc(2026, 11, 30),
      );
    });

    test('dice quién tiene algo en ella, y qué tiene cada día', () async {
      final week = await FakeAgendaGateway().loadWeek(monday);

      expect(week.dayAt(2), wednesday);
      expect(week.contains(DateTime.utc(2026, 11, 22)), isTrue);
      expect(week.contains(DateTime.utc(2026, 11, 23)), isFalse);
      expect(week.professionals.map((person) => person.fullName), [
        'Carla Rojas',
        'Marta Díaz',
      ]);
      // La cita de Ana es del miércoles; el domingo Carla no tiene turno.
      expect(
        week.columnOf(2, 'carla')!.entries.single.clientName,
        'Ana Torres',
      );
      expect(week.columnOf(0, 'carla')!.entries, isEmpty);
      expect(week.columnOf(6, 'carla'), isNull);
      // Se pinta desde que abre el primero hasta que cierra el último.
      expect(week.visibleSpan, const MinuteSpan(9 * 60, 20 * 60));
    });
  });

  group('lo que da la API de un tirón se reparte en sus días', () {
    const carla = '01a1eb20-0312-71ff-82d3-1c5177a5d9a8';
    const facial = '01a1eb20-1111-7000-8000-000000000001';

    dto.AppointmentResponse appointment(String id, String start, String end) =>
        dto.AppointmentResponse.fromJson({
          'id': id,
          'branchId': '01a1eb1f-f90d-71f7-ba3f-7963d50c515b',
          'origin': 'BOOKED',
          'visitStatus': 'CONFIRMED',
          'paymentStatus': 'UNPAID',
          'startsAt': start,
          'endsAt': end,
          'lateCancellationFrom': start,
          'currency': 'PEN',
          'totalAmount': 120.0,
          'depositRequired': 0,
          'lines': [
            {
              'id': 'l-$id',
              'serviceId': facial,
              'professionalId': carla,
              'equipmentIds': <String>[],
              'plannedStart': start,
              'plannedEnd': end,
              'cleanupMinutes': 0,
              'price': 120.0,
              'priceSource': 'BASE',
              'depositAmount': 0,
              'status': 'PENDING',
              'phases': <Map<String, dynamic>>[],
              'requiresConsent': false,
            },
          ],
        });

    final week =
        AgendaWeekAssembler(
          monday: monday,
          location: tz.getLocation('America/Lima'),
        ).assemble(
          professionals: [
            dto.ProfessionalResponse.fromJson({
              'id': carla,
              'fullName': 'Carla Rojas',
              'color': null,
            }),
          ],
          workDays: [
            for (final day in const ['2026-11-16', '2026-11-18'])
              dto.WorkDayResponse.fromJson({
                'employeeId': carla,
                'date': day,
                'status': 'WORKING',
                'segments': [
                  {'startsAt': '09:00', 'endsAt': '18:00'},
                ],
              }),
          ],
          services: [
            dto.ServiceSummaryResponse.fromJson({
              'id': facial,
              'categoryId': '01a1eb20-3333-7000-8000-000000000001',
              'name': 'Limpieza facial',
              'basePrice': 120.0,
              'currency': 'PEN',
              'hasVariants': false,
              'phased': false,
              'walkInAllowed': true,
              'active': true,
            }),
          ],
          appointments: [
            // Las 15:00 UTC del miércoles son las 10:00 en Lima.
            appointment('mie', '2026-11-18T15:00:00Z', '2026-11-18T16:00:00Z'),
            // Las 02:00 UTC del sábado son todavía las 21:00 del viernes en Lima.
            appointment('vie', '2026-11-21T02:00:00Z', '2026-11-21T03:00:00Z'),
          ],
          blocks: [
            // De las 17:00 del lunes a las 11:00 del martes, en Lima.
            dto.EmployeeBlockResponse.fromJson({
              'id': 'b1',
              'employeeId': carla,
              'startsAt': '2026-11-16T22:00:00Z',
              'endsAt': '2026-11-17T16:00:00Z',
              'reason': 'Curso',
            }),
          ],
          branchDays: [
            for (var day = 16; day <= 22; day++)
              dto.BranchDayResponse.fromJson({
                'date': '2026-11-$day',
                'status': day == 22 ? 'CLOSED' : 'OPEN',
                'slots': [
                  if (day != 22) {'opensAt': '09:00', 'closesAt': '20:00'},
                ],
                'ownHours': false,
              }),
          ],
          awaitingConsent: const {},
        );

    test('cada cita va al día en que empieza, en el reloj de la sede', () {
      expect(week.days[2].appointments.single.id, 'mie');
      expect(
        week.columnOf(2, carla)!.entries.single.span,
        const MinuteSpan(10 * 60, 11 * 60),
      );
      // La del viernes por la noche no se va al sábado por ser ya sábado en UTC.
      expect(week.days[4].appointments.single.id, 'vie');
      expect(week.columnOf(4, carla)!.entries.single.span.start, 21 * 60);
      expect(week.days[5].appointments, isEmpty);
    });

    test('un bloqueo sale en cada día que toca, recortado a él', () {
      expect(
        week.columnOf(0, carla)!.blocks.single.span,
        const MinuteSpan(17 * 60, 24 * 60),
      );
      expect(
        week.columnOf(1, carla)!.blocks.single.span,
        const MinuteSpan(0, 11 * 60),
      );
      expect(week.columnOf(2, carla)!.blocks, isEmpty);
    });

    test('los turnos y lo que hace el centro son los de cada día', () {
      expect(week.columnOf(0, carla)!.shifts, isNotEmpty);
      // El martes no tiene turno: sale solo por su bloqueo.
      expect(week.columnOf(1, carla)!.shifts, isEmpty);
      expect(week.columnOf(3, carla), isNull);
      expect(week.days[6].opening.open, isFalse);
      expect(week.days[0].opening.open, isTrue);
    });
  });

  group('la pantalla', () {
    late FakeAgendaGateway gateway;

    const reception = AgendaViewer(
      employeeId: 'rosa',
      frontDesk: true,
      clinicalPermission: false,
    );
    const marta = AgendaViewer(
      employeeId: 'marta',
      frontDesk: false,
      clinicalPermission: true,
    );

    Future<void> pumpWeek(
      WidgetTester tester, {
      AgendaViewer viewer = reception,
      void Function(String professionalId, int minute)? onBookAt,
      void Function(FakeAgendaGateway gateway)? setup,
    }) async {
      useTabletScreen(tester);
      gateway = FakeAgendaGateway();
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
              onNewAppointment: null,
              onBookAt: onBookAt,
              onAttendNow: null,
              onWaitlist: null,
              onSlotFreed: (_, _) {},
              onMoveAppointment: null,
              onHandOver: (_) {},
              onCompleteData: (_) {},
              onCharge: null,
              onDepositLeft: null,
              onSession: (_, _, _) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Semana'));
      await tester.pumpAndSettle();
    }

    testWidgets('enseña la semana del día que se ve, de lunes a domingo', (
      tester,
    ) async {
      await pumpWeek(tester);

      expect(gateway.loadedWeeks, [monday]);
      expect(find.text('16 nov – 22 nov'), findsOneWidget);
      expect(find.byType(WeekGrid), findsOneWidget);
      for (final day in const ['LUN', 'MIÉ', 'DOM']) {
        expect(find.text(day), findsOneWidget);
      }
      // De entrada, la de la primera; recepción no atiende. Su cita, en su día.
      expect(find.text('Ana Torres'), findsOneWidget);
      expect(find.text('1 servicio'), findsOneWidget);
      // El domingo el centro cierra.
      expect(find.text('Cerrado'), findsOneWidget);
      // Es la semana de hoy: no hace falta «Hoy».
      expect(find.text('Hoy'), findsNothing);
    });

    testWidgets('se elige de quién es, y quien atiende empieza por la suya', (
      tester,
    ) async {
      await pumpWeek(tester, viewer: marta);

      // La suya: no ve la cita de Ana, que es de Carla.
      expect(find.text('Ana Torres'), findsNothing);
      expect(find.text('Clienta de paso'), findsWidgets);

      await tester.tap(find.text('Carla Rojas'));
      await tester.pumpAndSettle();
      expect(find.text('Ana Torres'), findsOneWidget);
      // El domingo Carla no tiene turno, además de estar cerrado.
      expect(find.text('Cerrado'), findsOneWidget);
    });

    testWidgets('quien no tiene turno un día lo dice en su cabecera', (
      tester,
    ) async {
      await pumpWeek(
        tester,
        setup: (gateway) =>
            gateway.carlaDaysOff = const {DateTime.monday, DateTime.sunday},
      );

      expect(find.text('Sin turno'), findsOneWidget);
    });

    testWidgets('una cita se abre sobre la semana, con su día', (tester) async {
      await pumpWeek(tester);
      await tester.tap(find.text('Ana Torres'));
      await tester.pumpAndSettle();

      expect(find.text('MIÉRCOLES, 18 DE NOVIEMBRE'), findsOneWidget);
      expect(find.text('Ha llegado'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar el detalle'));
      await tester.pumpAndSettle();
      // Al cerrarla se sigue en la semana.
      expect(find.byType(WeekGrid), findsOneWidget);
    });

    testWidgets('lo que se hace con una cita se ve en la semana', (
      tester,
    ) async {
      await pumpWeek(tester);
      await tester.tap(find.text('Ana Torres'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ha llegado'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cerrar el detalle'));
      await tester.pumpAndSettle();

      expect(gateway.anaVisit, VisitStatus.arrived);
      expect(find.byType(WeekGrid), findsOneWidget);
      // La semana se ha vuelto a pedir, y su tarjeta ya lo dice.
      expect(gateway.loadedWeeks.length, greaterThan(1));
      expect(find.text('Llegó'), findsOneWidget);
    });

    testWidgets('las flechas van de semana en semana, y «Hoy» vuelve', (
      tester,
    ) async {
      await pumpWeek(tester);

      await tester.tap(find.byTooltip('Semana siguiente'));
      await tester.pumpAndSettle();
      expect(find.text('23 nov – 29 nov'), findsOneWidget);
      expect(gateway.loadedWeeks.last, DateTime.utc(2026, 11, 23));
      expect(find.text('Ana Torres'), findsNothing);

      await tester.tap(find.text('Hoy'));
      await tester.pumpAndSettle();
      expect(find.text('16 nov – 22 nov'), findsOneWidget);

      await tester.tap(find.byTooltip('Semana anterior'));
      await tester.pumpAndSettle();
      expect(find.text('9 nov – 15 nov'), findsOneWidget);
    });

    testWidgets('la cabecera de un día lleva a verlo entero', (tester) async {
      await pumpWeek(tester);

      await tester.tap(find.text('VIE'));
      await tester.pumpAndSettle();
      expect(find.byType(WeekGrid), findsNothing);
      expect(find.text('viernes, 20 de noviembre'), findsOneWidget);
      expect(gateway.loadedDays.last, DateTime.utc(2026, 11, 20));
      // Y al volver a la semana, es la de ese día.
      await tester.tap(find.text('Semana'));
      await tester.pumpAndSettle();
      expect(find.text('16 nov – 22 nov'), findsOneWidget);
    });

    testWidgets('en un rato libre se reserva para ese día y esa hora', (
      tester,
    ) async {
      final asked = <(String, int)>[];
      await pumpWeek(
        tester,
        // Una profesional que reserva: va derecha a la cita.
        viewer: const AgendaViewer(
          employeeId: 'carla',
          frontDesk: false,
          clinicalPermission: true,
        ),
        onBookAt: (professionalId, minute) =>
            asked.add((professionalId, minute)),
      );

      // Un rato libre del viernes: su columna es la quinta.
      final friday = find.byKey(const ValueKey('column-4'));
      await tester.tapAt(tester.getTopLeft(friday) + const Offset(40, 6));
      await tester.pumpAndSettle();

      // El día que se ve pasa a ser ese, que es de donde sale la reserva.
      expect(gateway.loadedDays.last, DateTime.utc(2026, 11, 20));
      expect(asked, [('carla', 9 * 60)]);
    });

    testWidgets('donde no tiene turno no hay rato que dar', (tester) async {
      final asked = <(String, int)>[];
      await pumpWeek(
        tester,
        viewer: const AgendaViewer(
          employeeId: 'carla',
          frontDesk: false,
          clinicalPermission: true,
        ),
        onBookAt: (professionalId, minute) =>
            asked.add((professionalId, minute)),
      );

      final sunday = find.byKey(const ValueKey('column-6'));
      await tester.tapAt(tester.getTopLeft(sunday) + const Offset(40, 6));
      await tester.pumpAndSettle();

      expect(asked, isEmpty);
    });

    testWidgets('lo que cambia en otra tablet llega sin tocar nada', (
      tester,
    ) async {
      await pumpWeek(tester);
      expect(find.text('Confirmada'), findsOneWidget);
      // La primera consulta solo deja apuntado desde dónde seguir preguntando.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      gateway
        ..anaVisit = VisitStatus.arrived
        ..changedElsewhere = true;
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(find.text('Llegó'), findsOneWidget);
    });

    testWidgets('si no se puede cargar lo dice y deja reintentar', (
      tester,
    ) async {
      await pumpWeek(
        tester,
        setup: (gateway) => gateway.weekFailure = const AgendaFailure(
          AgendaFailureReason.unexpected,
        ),
      );
      expect(find.text('No se ha podido cargar la agenda.'), findsOneWidget);

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Ana Torres'), findsOneWidget);
    });

    testWidgets('una semana sin nadie en turno lo dice', (tester) async {
      await pumpWeek(tester, setup: (gateway) => gateway.nobody = true);

      expect(find.text('Nadie tiene turno esta semana.'), findsOneWidget);
    });
  });
}
