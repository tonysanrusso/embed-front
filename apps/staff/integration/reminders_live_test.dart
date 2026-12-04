import 'dart:convert';
import 'dart:io';

import 'package:embed_staff/core/api/api_client.dart';
import 'package:embed_staff/core/api/branch_directory.dart';
import 'package:embed_staff/features/access/data/access_api_gateway.dart';
import 'package:embed_staff/features/reminders/data/reminders_api_gateway.dart';
import 'package:embed_staff/features/reminders/domain/model/reminder.dart';
import 'package:embed_staff/features/reminders/domain/model/reminders_failure.dart';
import 'package:embed_staff/features/reminders/presentation/reminders_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Los recordatorios contra el back de verdad, con los adaptadores que usa la app.
///
/// No forma parte de `flutter test`: necesita el back en el 8081 y los datos de ejemplo de
/// embed-back cargados. Se lanza a propósito:
///
///     flutter test integration/reminders_live_test.dart
///
/// Deja un rastro que no se puede deshacer, y que es el normal de usar la app: el último
/// recordatorio del día más lejano con citas queda como enviado.
void main() {
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final deviceToken =
      (sample['device'] as Map<String, dynamic>)['token'] as String;
  final pins = sample['pins'] as Map<String, dynamic>;

  Future<RemindersApiGateway> enter(String who) async {
    final client = ApiClient(baseUrl: sample['api'] as String);
    addTearDown(client.close);
    final access = AccessApiGateway(client);
    final employees = (await access.pinRoster(deviceToken: deviceToken))
        .employees;
    await access.loginWithPin(
      deviceToken: deviceToken,
      employeeId: employees.firstWhere((e) => e.fullName == who).id,
      pin: pins[who] as String,
    );
    return RemindersApiGateway(client, BranchDirectory(client));
  }

  test(
    'recepción ve los recordatorios de cada día y apunta el que envía',
    () async {
      final gateway = await enter('Rosa Mendoza');
      final today = await gateway.today();
      expect(today.hour, 0);

      // De hoy a dos semanas: cada cita, en su día, con su mensaje y su enlace de WhatsApp.
      (DateTime, Reminder)? last;
      // Lo que la revisión del día dice que se puede adelantar de alguna cita.
      final seen = <ReminderPending>{};
      for (var ahead = 0; ahead <= RemindersScreen.horizonDays; ahead++) {
        final day = DateTime(today.year, today.month, today.day + ahead);
        final reminders = await gateway.reminders(day);
        for (final filter in ReminderFilter.values) {
          expect(
            reminders.count(filter),
            lessThanOrEqualTo(reminders.all.length),
          );
        }
        for (final reminder in reminders.all) {
          expect(
            DateTime(
              reminder.startsAt.year,
              reminder.startsAt.month,
              reminder.startsAt.day,
            ),
            day,
          );
          expect(reminder.clientName, isNotEmpty);
          expect(reminder.clientId, isNotEmpty);
          seen.addAll(reminder.pending);
          expect(reminder.message, isNotEmpty);
          expect(reminder.whatsappLink.host, 'wa.me');
          expect(
            reminder.whatsappLink.queryParameters['text'],
            reminder.message,
          );
          expect(reminder.sent, reminder.sentAt != null);
          last = (day, reminder);
        }
      }

      // En los datos de ejemplo casi todas vienen por primera vez.
      if (last != null) {
        expect(seen, contains(ReminderPending.firstVisit));
      }

      // Uno que no es de ninguna cita no tiene qué recordar.
      await expectLater(
        gateway.markSent('00000000-0000-7000-8000-000000000000'),
        throwsA(
          isA<RemindersFailure>().having(
            (failure) => failure.reason,
            'reason',
            RemindersFailureReason.appointmentGone,
          ),
        ),
      );

      final chosen = last;
      if (chosen == null) {
        // Sin citas por delante no hay nada que apuntar.
        return;
      }
      final (day, reminder) = chosen;
      Future<Reminder> read() async =>
          (await gateway.reminders(day)).all
              .firstWhere((r) => r.appointmentId == reminder.appointmentId);

      // Queda como enviado, con su hora y con el mensaje que salió.
      await gateway.markSent(reminder.appointmentId);
      final sent = await read();
      expect(sent.sent, isTrue);
      expect(sent.sentAt, isNotNull);
      expect(sent.message, reminder.message);
      // Apuntarlo otra vez no cambia nada: cuenta el primero.
      await gateway.markSent(reminder.appointmentId);
      expect((await read()).sentAt, sent.sentAt);
    },
  );

  test('quien tiene varias citas un mismo día recibe un solo mensaje, con todas sus horas', () async {
    final gateway = await enter('Rosa Mendoza');
    final today = await gateway.today();
    String hour(DateTime at) =>
        '${at.hour.toString().padLeft(2, '0')}:'
        '${at.minute.toString().padLeft(2, '0')}';

    var found = 0;
    for (var ahead = 0; ahead <= RemindersScreen.horizonDays; ahead++) {
      final day = DateTime(today.year, today.month, today.day + ahead);
      final byClient = <String, List<Reminder>>{};
      for (final reminder in (await gateway.reminders(day)).all) {
        byClient.putIfAbsent(reminder.clientId, () => []).add(reminder);
      }
      for (final sameDay in byClient.values.where((all) => all.length > 1)) {
        found++;
        // Aún sin enviar, las filas llevan todas el mensaje del día entero. Una ya
        // enviada conserva el texto que salió, que pudo ser de antes de la otra cita.
        final unsent = sameDay.where((reminder) => !reminder.sent).toList();
        for (final reminder in unsent) {
          expect(reminder.message, unsent.first.message);
          for (final other in sameDay) {
            expect(reminder.message, contains(hour(other.startsAt)));
            for (final service in other.services) {
              expect(reminder.message, contains(service));
            }
          }
        }
      }
    }
    if (found == 0) {
      markTestSkipped(
        'en los datos de ejemplo no hay nadie con dos citas un mismo día',
      );
    }
  });

  test('una profesional no lleva los recordatorios', () async {
    final gateway = await enter('Carla Rojas');
    final today = await gateway.today();
    await expectLater(
      gateway.reminders(today),
      throwsA(isA<RemindersFailure>()),
    );
  });
}
