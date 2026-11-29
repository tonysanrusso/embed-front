import 'dart:convert';
import 'dart:io';

import 'package:embed_staff/core/api/api_client.dart';
import 'package:embed_staff/core/api/branch_directory.dart';
import 'package:embed_staff/features/access/data/access_api_gateway.dart';
import 'package:embed_staff/features/agenda/data/agenda_api_gateway.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_block.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_day.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/offline_action.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_action.dart';
import 'package:embed_staff/features/booking/data/booking_api_gateway.dart';
import 'package:embed_staff/features/clients/data/clients_api_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/live_booking.dart';

/// La agenda contra el back real del entorno local, entrando como recepción.
///
/// No forma parte de `flutter test`: necesita el back en el 8081 y los datos de ejemplo de
/// embed-back cargados. Se lanza a propósito:
///
///     flutter test integration/agenda_live_test.dart
void main() {
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final deviceToken =
      (sample['device'] as Map<String, dynamic>)['token'] as String;
  final pins = sample['pins'] as Map<String, dynamic>;

  test(
    'una profesional ve las notas que dejó sin escribir en días anteriores',
    () async {
      final client = ApiClient(baseUrl: sample['api'] as String);
      addTearDown(client.close);
      final access = AccessApiGateway(client);
      final employees = (await access.pinRoster(deviceToken: deviceToken))
          .employees;
      await access.loginWithPin(
        deviceToken: deviceToken,
        employeeId: employees
            .firstWhere((e) => e.fullName == 'Lucía Fernández')
            .id,
        pin: pins['Lucía Fernández'] as String,
      );
      final agenda = AgendaApiGateway(client, BranchDirectory(client));
      final today = (await agenda.now()).day;

      // Las que haya: cada una es de antes de hoy, dice de qué servicio es y su cita sigue
      // en la agenda de aquel día, que es de donde se abre.
      final earlier = await agenda.earlierNotes();
      for (final note in earlier) {
        expect(note.day.isBefore(today), isTrue);
        expect(note.serviceName, isNotEmpty);
      }
      if (earlier.isNotEmpty) {
        final note = earlier.first;
        final day = await agenda.loadDay(note.day);
        final appointment = day.appointment(note.appointmentId);
        expect(appointment, isNotNull);
        expect(
          appointment!.services.map((service) => service.lineId),
          contains(note.lineId),
        );
      }
      // ignore: avoid_print
      print('notas de días anteriores: ${earlier.length}');
    },
  );

  test(
    'recepción ve la agenda de un día con nombres y en la hora de la sede',
    () async {
      final client = ApiClient(baseUrl: sample['api'] as String);
      addTearDown(client.close);
      final access = AccessApiGateway(client);
      final employees = (await access.pinRoster(deviceToken: deviceToken))
          .employees;
      await access.loginWithPin(
        deviceToken: deviceToken,
        employeeId: employees
            .firstWhere((e) => e.fullName == 'Rosa Mendoza')
            .id,
        pin: pins['Rosa Mendoza'] as String,
      );
      final agenda = AgendaApiGateway(client, BranchDirectory(client));

      final moment = await agenda.now();
      expect(moment.minuteOfDay, inInclusiveRange(0, 24 * 60 - 1));

      // Los datos de ejemplo crean citas en los días siguientes a su carga: se busca el
      // primero de la próxima semana que tenga alguna.
      AgendaDay? schedule;
      for (var offset = 0; offset < 7 && schedule == null; offset++) {
        final day = DateTime.utc(
          moment.day.year,
          moment.day.month,
          moment.day.day + offset,
        );
        final candidate = await agenda.loadDay(day);
        if (candidate.columns.any((column) => column.entries.isNotEmpty)) {
          schedule = candidate;
        }
      }
      expect(
        schedule,
        isNotNull,
        reason: 'no hay citas en los próximos 7 días',
      );

      final columns = schedule!.columns;
      expect(
        columns.map((column) => column.professional.fullName),
        containsAll(['Carla Rojas', 'Lucía Fernández', 'Marta Díaz']),
      );
      // Recepción no es profesional: no tiene columna aunque trabaje.
      expect(
        columns.map((column) => column.professional.fullName),
        isNot(contains('Rosa Mendoza')),
      );

      final opening = schedule.opening.span!;
      final entries = columns.expand((column) => column.entries).toList();
      for (final entry in entries) {
        expect(entry.serviceName, isNotEmpty);
        // En la hora de la sede, las citas caen dentro del horario de apertura; en UTC
        // caerían cinco horas más tarde.
        expect(entry.span.start, greaterThanOrEqualTo(opening.start));
        expect(entry.span.end, lessThanOrEqualTo(opening.end));
      }
      expect(columns.every((column) => column.shifts.isNotEmpty), isTrue);

      final first = await agenda.changesSince(null);
      expect(first.changed, isFalse);
      // El servidor da el cursor con cinco segundos de solape para no perder un cambio
      // que se esté guardando: lo que otra prueba acabe de tocar puede salir otra vez,
      // así que aquí solo se comprueba que el cursor sirve para seguir preguntando.
      final second = await agenda.changesSince(first.cursor);
      expect(second.cursor, isNotEmpty);
    },
  );

  /// Entra como recepción y devuelve el cliente con su sesión.
  Future<ApiClient> reception() async {
    final client = ApiClient(baseUrl: sample['api'] as String);
    addTearDown(client.close);
    final access = AccessApiGateway(client);
    final employees = (await access.pinRoster(deviceToken: deviceToken))
        .employees;
    await access.loginWithPin(
      deviceToken: deviceToken,
      employeeId: employees.firstWhere((e) => e.fullName == 'Rosa Mendoza').id,
      pin: pins['Rosa Mendoza'] as String,
    );
    return client;
  }

  test('recepción bloquea un rato a una profesional y lo quita', () async {
    final client = await reception();
    final agenda = AgendaApiGateway(client, BranchDirectory(client));
    const reason = 'Prueba automática del frontal';
    final today = (await agenda.now()).day;
    final day = DateTime.utc(today.year, today.month, today.day + 5);
    final professional = (await agenda.loadDay(day)).columns.first.professional;
    Future<List<AgendaBlock>> mine() async => [
      for (final column in (await agenda.loadDay(day)).columns)
        if (column.professional.id == professional.id)
          for (final block in column.blocks)
            if (block.reason == reason) block,
    ];
    // Si una pasada anterior no terminó, se quita lo que dejó.
    for (final left in await mine()) {
      await agenda.removeBlock(left.id);
    }

    await agenda.addBlock(
      professionalId: professional.id,
      day: day,
      startMinute: 13 * 60,
      endMinute: 14 * 60 + 15,
      reason: reason,
    );
    final block = (await mine()).single;
    // Va y vuelve en la hora de la sede.
    expect((block.span.start, block.span.end), (13 * 60, 14 * 60 + 15));

    await agenda.removeBlock(block.id);
    expect(await mine(), isEmpty);
    // Quitado desde otra tablet, se dice que ya no está.
    await expectLater(
      agenda.removeBlock(block.id),
      throwsA(
        isA<AgendaFailure>().having(
          (failure) => failure.reason,
          'reason',
          AgendaFailureReason.outdated,
        ),
      ),
    );
  });

  test('a una cita que espera su adelanto se le da más plazo', () async {
    final client = await reception();
    final branches = BranchDirectory(client);
    final agenda = AgendaApiGateway(client, branches);
    final booking = BookingApiGateway(client, branches);
    final clients = ClientsApiGateway(client, branches);

    // La radiofrecuencia pide adelanto: la cita queda a la espera, con su plazo.
    final clientId = (await clients.duplicates('+51900000099')).single.id;
    final note = 'Prueba automática del plazo · ${DateTime.now()}';
    final (:day, professional: _) = await bookService(
      booking,
      agenda,
      serviceName: 'Radiofrecuencia facial',
      clientId: clientId,
      note: note,
    );
    Future<AgendaAppointment> booked() async =>
        (await agenda.loadDay(day)).appointments
            .singleWhere((appointment) => appointment.notes == note);
    addTearDown(
      () async => agenda.act((await booked()).id, VisitAction.cancel),
    );

    final appointment = await booked();
    expect(appointment.awaitsDeposit, isTrue);
    final due = appointment.depositDue!;

    final later = due.add(const Duration(days: 1));
    await agenda.extendDeposit(appointment.id, later);
    expect((await booked()).depositDue, later);

    // Lo apuntado sin conexión se envía de una vez, y cada cosa vuelve con lo que le pasó:
    // la llegada de una cita que aún espera su adelanto no se admite, ni la de una que no
    // existe; y enviarlo dos veces da lo mismo.
    OfflineAction arrival(String id, String appointmentId) => OfflineAction(
      id: id,
      kind: OfflineActionKind.arrived,
      appointmentId: appointmentId,
      at: DateTime.now().toUtc(),
      about: 'Prueba',
    );
    final queued = [
      arrival('01a1f000-0000-4000-8000-0000000000a1', appointment.id),
      arrival(
        '01a1f000-0000-4000-8000-0000000000a2',
        '00000000-0000-7000-8000-000000000000',
      ),
    ];
    for (var attempt = 0; attempt < 2; attempt++) {
      final outcomes = await agenda.syncOffline(queued);
      expect(outcomes.map((outcome) => outcome.action.id), [
        queued[0].id,
        queued[1].id,
      ]);
      expect(outcomes.map((outcome) => outcome.applied), [false, false]);
      expect(outcomes.every((outcome) => outcome.why != null), isTrue);
    }
    expect((await booked()).awaitsDeposit, isTrue);
  });
}
