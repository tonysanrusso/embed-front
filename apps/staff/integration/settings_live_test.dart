import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:embed_staff/core/api/api_client.dart';
import 'package:embed_staff/features/booking/domain/model/booking_line.dart';
import 'package:embed_staff/features/booking/data/booking_api_gateway.dart';
import 'package:embed_staff/features/agenda/domain/model/day_opening.dart';
import 'package:embed_staff/features/agenda/data/agenda_api_gateway.dart';
import 'package:embed_staff/features/access/data/access_api_gateway.dart';
import 'package:embed_staff/features/settings/domain/model/activity_entry.dart';
import 'package:embed_staff/features/settings/data/business_api_gateway.dart';
import 'package:embed_staff/core/api/branch_directory.dart';
import 'package:embed_staff/features/settings/data/cash_settings_api_gateway.dart';
import 'package:embed_staff/features/settings/data/catalog_api_gateway.dart';
import 'package:embed_staff/features/clients/data/clients_api_gateway.dart';
import 'package:embed_staff/features/settings/data/center_rules_api_gateway.dart';
import 'package:embed_staff/features/settings/data/client_import_api_gateway.dart';
import 'package:embed_staff/features/settings/data/data_exports_api_gateway.dart';
import 'package:embed_staff/features/settings/data/devices_api_gateway.dart';
import 'package:embed_staff/features/settings/data/documents_api_gateway.dart';
import 'package:embed_staff/features/settings/data/messages_api_gateway.dart';
import 'package:embed_staff/features/settings/data/reports_api_gateway.dart';
import 'package:embed_staff/features/settings/data/resources_api_gateway.dart';
import 'package:embed_staff/features/settings/data/schedule_api_gateway.dart';
import 'package:embed_staff/features/settings/data/session_notes_api_gateway.dart';
import 'package:embed_staff/features/settings/data/setup_api_gateway.dart';
import 'package:embed_staff/features/settings/data/skip_reasons_api_gateway.dart';
import 'package:embed_staff/features/settings/data/staff_schedule_api_gateway.dart';
import 'package:embed_staff/features/settings/data/team_api_gateway.dart';
import 'package:embed_staff/features/settings/domain/model/accepted_method.dart';
import 'package:embed_staff/features/settings/domain/model/branch_contact.dart';
import 'package:embed_staff/features/settings/domain/model/business_data.dart';
import 'package:embed_staff/features/settings/domain/model/cash_rules.dart';
import 'package:embed_staff/features/settings/domain/model/catalog.dart';
import 'package:embed_staff/features/settings/domain/model/center_messages.dart';
import 'package:embed_staff/features/settings/domain/model/center_resources.dart';
import 'package:embed_staff/features/settings/domain/model/center_rules.dart';
import 'package:embed_staff/features/settings/domain/model/center_setup.dart';
import 'package:embed_staff/features/settings/domain/model/center_templates.dart';
import 'package:embed_staff/features/settings/domain/model/client_import.dart';
import 'package:embed_staff/features/settings/domain/model/data_exports.dart';
import 'package:embed_staff/features/settings/domain/model/report.dart';
import 'package:embed_staff/features/settings/domain/model/session_notes.dart';
import 'package:embed_staff/features/settings/domain/model/settings_failure.dart';
import 'package:embed_staff/features/settings/domain/model/ticket_printer_setup.dart';
import 'package:embed_staff/features/settings/domain/model/skip_reasons.dart';
import 'package:embed_staff/features/settings/domain/model/staff_exception.dart';
import 'package:embed_staff/features/settings/domain/model/staff_schedule.dart';
import 'package:embed_staff/features/settings/domain/model/team_member.dart';
import 'package:embed_staff/features/settings/domain/model/week_hours.dart';
import 'package:flutter_test/flutter_test.dart';

/// Los ajustes contra el back real del entorno local.
///
/// No forma parte de `flutter test`: necesita el back en el 8081 y los datos de ejemplo de
/// embed-back cargados. Se lanza a propósito:
///
///     flutter test integration/settings_live_test.dart
void main() {
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final deviceToken =
      (sample['device'] as Map<String, dynamic>)['token'] as String;
  final pins = sample['pins'] as Map<String, dynamic>;

  /// Abre sesión con el PIN de esa persona y devuelve el cliente con su sesión.
  Future<ApiClient> session(String who) async {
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
    return client;
  }

  /// Los ajustes de caja con la sesión de esa persona.
  Future<CashSettingsApiGateway> enter(String who) async =>
      CashSettingsApiGateway(await session(who));

  test(
    'una administradora cambia los datos del negocio y los deja como estaban',
    () async {
      final client = await session('Valeria Quispe');
      final business = BusinessApiGateway(client, BranchDirectory(client));
      final sheet = await business.sheet();
      final before = sheet.data;
      // Los regímenes y el nombre del documento son los del país del centro.
      expect(sheet.taxIdName, 'RUC');
      // Once cifras: se escribe con el teclado numérico.
      expect(sheet.taxIdDigitsOnly, isTrue);
      expect([
        for (final regime in sheet.taxRegimes) regime.code,
      ], containsAll(['NRUS', 'RMT', 'GENERAL']));
      // Los tipos de centro los da la plataforma, con su nombre: no están fijados en la app.
      expect(
        [for (final type in sheet.centerTypes) (type.code, type.name)],
        containsAll([
          ('AESTHETIC', 'Estética'),
          ('HAIR', 'Peluquería y barbería'),
        ]),
      );
      expect([
        for (final type in sheet.centerTypes) type.code,
      ], isNot(contains('MIXED')));

      try {
        final changed = BusinessData(
          tradeName: '${before.tradeName} (prueba)',
          legalName: before.legalName,
          taxId: before.taxId,
          taxRegimeCode: before.taxRegimeCode == 'RMT' ? 'GENERAL' : 'RMT',
          // De varios tipos a la vez: no hay un «mixto».
          centerTypes: before.centerTypes.contains('HAIR')
              ? {'AESTHETIC'}
              : {...before.centerTypes, 'HAIR'},
          clientTerm: before.clientTerm == 'PACIENTE' ? 'CLIENTE' : 'PACIENTE',
        );
        expect(await business.save(changed), changed);
        expect((await business.sheet()).data, changed);
        // El nombre nuevo es el que ve ya el resto de la app, y con él la palabra con la
        // que el centro llama a quien atiende: singular, plural y género para concordar.
        final center = await AccessApiGateway(client).ownCenter();
        expect(center.tradeName, changed.tradeName);
        final chosen = sheet.clientTerms.firstWhere(
          (term) => term.code == changed.clientTerm,
        );
        expect(center.clientTerm.plural, chosen.plural);
        expect(center.clientTerm.feminine, isFalse);
        // El centro de ejemplo es de estética: tiene la ficha clínica y las fotos.
        expect(center.clinicalRecord, isTrue);
        expect(center.clinicalPhotos, isTrue);
        expect([
          for (final term in sheet.clientTerms) term.code,
        ], containsAll(['CLIENTE', 'CLIENTA', 'PACIENTE']));

        // Un documento que no tiene el formato del país no se guarda.
        await expectLater(
          business.save(
            BusinessData(
              tradeName: changed.tradeName,
              legalName: null,
              taxId: '123',
              taxRegimeCode: changed.taxRegimeCode,
              centerTypes: changed.centerTypes,
              clientTerm: changed.clientTerm,
            ),
          ),
          throwsA(
            isA<SettingsFailure>().having(
              (failure) => failure.reason,
              'reason',
              SettingsFailureReason.taxIdInvalid,
            ),
          ),
        );
        expect((await business.sheet()).data, changed);
      } finally {
        await business.save(before);
      }
      expect((await business.sheet()).data, before);
    },
  );

  test(
    'una administradora pone el logo del centro, lo cambia y lo quita',
    () async {
      final client = await session('Valeria Quispe');
      final business = BusinessApiGateway(client, BranchDirectory(client));
      final before = await business.logo();
      // Dos PNG de un píxel, distintos entre sí.
      final first = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
      );
      final second = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
      );
      try {
        await business.saveLogo(first);
        expect(await business.logo(), first);
        await business.saveLogo(second);
        expect(await business.logo(), second);
        // Lo que no es una imagen no se guarda, y el que había sigue.
        await expectLater(
          business.saveLogo(utf8.encode('esto no es una imagen')),
          throwsA(
            isA<SettingsFailure>().having(
              (failure) => failure.reason,
              'reason',
              SettingsFailureReason.invalid,
            ),
          ),
        );
        expect(await business.logo(), second);
        // Sin logo no es un fallo: es que no tiene.
        await business.removeLogo();
        expect(await business.logo(), isNull);
      } finally {
        if (before == null) {
          await business.removeLogo();
        } else {
          await business.saveLogo(before);
        }
      }
      expect(await business.logo(), before);
      // Recepción lo ve, porque sale en el ticket, pero no lo cambia.
      final reception = await session('Rosa Mendoza');
      final other = BusinessApiGateway(reception, BranchDirectory(reception));
      expect(await other.logo(), before);
      await expectLater(other.saveLogo(first), throwsA(isA<SettingsFailure>()));
    },
  );

  test(
    'una administradora cambia el horario de la semana y lo deja como estaba',
    () async {
      final client = await session('Valeria Quispe');
      final schedule = ScheduleApiGateway(client, BranchDirectory(client));
      final before = await schedule.week();
      // El centro de ejemplo abre de lunes a sábado y cierra los domingos.
      expect(before.opensOn(1), isTrue);
      expect(before.opensOn(7), isFalse);

      try {
        // El sábado pasa a horario partido y el domingo se abre como el lunes.
        final changed = before
            .withDay(6, const [
              OpeningSlot(opens: 9 * 60, closes: 13 * 60),
              OpeningSlot(opens: 16 * 60, closes: 19 * 60),
            ])
            .opening(7);
        expect(await schedule.saveWeek(changed), changed);
        expect(await schedule.week(), changed);
        // Cuántas citas quedan fuera lo dice el servidor; aquí basta con que conteste.
        expect(await schedule.affectedAppointments(), greaterThanOrEqualTo(0));

        // Dos tramos que se pisan no se guardan.
        await expectLater(
          schedule.saveWeek(
            before.withDay(1, const [
              OpeningSlot(opens: 9 * 60, closes: 14 * 60),
              OpeningSlot(opens: 13 * 60, closes: 20 * 60),
            ]),
          ),
          throwsA(
            isA<SettingsFailure>().having(
              (failure) => failure.reason,
              'reason',
              SettingsFailureReason.invalid,
            ),
          ),
        );
        expect(await schedule.week(), changed);
      } finally {
        await schedule.saveWeek(before);
      }
      expect(await schedule.week(), before);
    },
  );

  test(
    'una administradora añade y quita días distintos, y decide un feriado',
    () async {
      final client = await session('Valeria Quispe');
      final schedule = ScheduleApiGateway(client, BranchDirectory(client));
      final before = await schedule.distinctDays();
      // Muy lejos, para no tocar la agenda de nadie.
      final first = DateTime(before.today.year + 3, 1, 10);
      final last = DateTime(before.today.year + 3, 1, 12);
      final middle = DateTime(before.today.year + 3, 1, 11);
      const morning = [OpeningSlot(opens: 9 * 60, closes: 13 * 60)];

      try {
        await schedule.addClosure(from: first, to: last, reason: 'Prueba');
        await schedule.saveSpecialDay(
          day: middle,
          slots: morning,
          reason: null,
        );
        final days = await schedule.distinctDays();
        final closure = days.upcoming.firstWhere(
          (day) => day.closed && day.from == first,
        );
        expect(closure.to, last);
        expect(closure.reason, 'Prueba');
        final special = days.upcoming.firstWhere(
          (day) => !day.closed && day.from == middle,
        );
        expect(special.slots, morning);
        // El día con horario propio cae dentro del cierre: manda el cierre.
        expect(days.shadowed(special), isTrue);
        expect(days.over(middle)!.closed, isTrue);

        // La agenda de ese día lo dice: el centro cierra, y por qué.
        final agenda = AgendaApiGateway(client, BranchDirectory(client));
        final closedDay = await agenda.loadDay(
          DateTime.utc(first.year, first.month, first.day),
        );
        expect(closedDay.opening.kind, DayOpeningKind.closure);
        expect(closedDay.opening.occasion, 'Prueba');
        expect(closedDay.opening.hours, isEmpty);

        // Y al reservar ese día no hay horas, y se sabe por qué.
        final booking = BookingApiGateway(client, BranchDirectory(client));
        final catalog = await booking.loadCatalog();
        final service = catalog.services.first;
        final choices = await booking.serviceChoices(service.id);
        final offer = await booking.findSlots(
          day: first,
          clientId: null,
          lines: [
            BookingLine(
              service: service,
              professional: catalog.professionals.firstWhere(
                (p) => choices.professionalIds.contains(p.id),
              ),
            ),
          ],
          fromNow: false,
        );
        expect(offer.slots, isEmpty);
        expect(offer.closed, isNotNull);
        expect(offer.closed!.holiday, isFalse);
        expect(offer.closed!.occasion, 'Prueba');

        // Guardar otra vez ese día sustituye su horario.
        await schedule.saveSpecialDay(
          day: middle,
          slots: const [OpeningSlot(opens: 10 * 60, closes: 12 * 60)],
        );
        expect(
          (await schedule.distinctDays()).upcoming
              .where((day) => !day.closed && day.from == middle)
              .single
              .slots
              .single
              .opens,
          10 * 60,
        );
      } finally {
        for (final day in (await schedule.distinctDays()).upcoming) {
          if (!day.from.isBefore(first) && !day.to.isAfter(last)) {
            await schedule.removeDistinctDay(day);
          }
        }
      }
      expect(
        (await schedule.distinctDays()).upcoming.where(
          (day) => !day.from.isBefore(first) && !day.to.isAfter(last),
        ),
        isEmpty,
      );

      // Los feriados del país llegan por fecha; uno se abre y se deja como estaba.
      final holidays = await schedule.holidays(before.today.year + 1);
      expect(holidays, isNotEmpty);
      for (final (index, holiday) in holidays.indexed.skip(1)) {
        expect(holiday.day.isBefore(holidays[index - 1].day), isFalse);
      }
      final holiday = holidays.first;
      try {
        await schedule.decideHoliday(holiday.id, open: !holiday.open);
        expect(
          (await schedule.holidays(holiday.day.year))
              .firstWhere((other) => other.id == holiday.id)
              .open,
          !holiday.open,
        );
      } finally {
        await schedule.decideHoliday(holiday.id, open: holiday.open);
      }
    },
  );

  test(
    'una administradora cambia el contacto de la sede y lo deja como estaba',
    () async {
      final client = await session('Valeria Quispe');
      final branches = BranchDirectory(client);
      final business = BusinessApiGateway(client, branches);
      final before = await business.contact();
      final sede = await branches.main();

      try {
        const changed = BranchContact(
          address: 'Calle de la Prueba 123, Lima',
          phone: '(01) 555 0100',
          whatsapp: '+51900000001',
        );
        expect(await business.saveContact(changed), changed);
        expect(await business.contact(), changed);
        // Guardar el contacto no le cambia a la sede ni el nombre ni la zona horaria.
        final after = await BranchDirectory(client).main();
        expect(after.id, sede.id);
        expect(after.location.name, sede.location.name);

        // Un WhatsApp sin el prefijo del país no se guarda.
        await expectLater(
          business.saveContact(
            const BranchContact(
              address: null,
              phone: null,
              whatsapp: '900000001',
            ),
          ),
          throwsA(
            isA<SettingsFailure>().having(
              (failure) => failure.reason,
              'reason',
              SettingsFailureReason.invalid,
            ),
          ),
        );
        expect(await business.contact(), changed);

        // Y se puede dejar todo en blanco.
        const empty = BranchContact(address: null, phone: null, whatsapp: null);
        expect(await business.saveContact(empty), empty);
      } finally {
        await business.saveContact(before);
      }
      expect(await business.contact(), before);
    },
  );

  test('una administradora da de alta a alguien, le pone PIN y dice que ya no trabaja aquí', () async {
    final client = await session('Valeria Quispe');
    final team = TeamApiGateway(client);
    final hours = StaffScheduleApiGateway(client, BranchDirectory(client));
    const shiftName = 'Turno de prueba';
    const name = 'Prueba del frontal';
    const levelName = 'Nivel de prueba';
    String? levelId;
    final before = await team.sheet();
    // El equipo de ejemplo: Valeria administra y Rosa lleva la recepción, las dos con PIN.
    final valeria = before.members.firstWhere(
      (member) => member.data.fullName == 'Valeria Quispe',
    );
    expect(valeria.data.administers, isTrue);
    expect(valeria.pinSet, isTrue);
    expect(before.documentKinds.map((kind) => kind.code), contains('DNI'));

    const data = TeamMemberData(
      fullName: name,
      roles: {TeamRole.professional},
      color: '#3E5C76',
      phone: '+51900000002',
      clinicalPermission: true,
      schedulingPermission: true,
      chargingPermission: false,
      active: true,
    );
    // No hay forma de borrar a nadie: la prueba reutiliza a la suya de una vez para otra.
    final earlier = before.members
        .where((member) => member.data.fullName == name)
        .firstOrNull;
    final member = earlier == null
        ? await team.add(data)
        : await team.save(earlier.id, data);
    try {
      expect(member.data, data);
      expect((await team.sheet()).byId(member.id)!.data, data);

      // Un nivel: se añade (o se vuelve a usar el de la vez anterior), se le da a alguien,
      // y entonces no se puede quitar.
      await team.addLevel(levelName);
      final level = (await team.sheet()).levels.firstWhere(
        (level) => level.name == levelName,
      );
      levelId = level.id;
      final leveled = TeamMemberData(
        fullName: name,
        roles: data.roles,
        color: data.color,
        phone: data.phone,
        levelId: level.id,
        clinicalPermission: true,
        schedulingPermission: true,
        chargingPermission: false,
        active: true,
      );
      expect((await team.save(member.id, leveled)).data.levelId, level.id);
      expect((await team.sheet()).withLevel(level.id), 1);
      await expectLater(
        team.removeLevel(level.id),
        throwsA(
          isA<SettingsFailure>().having(
            (failure) => failure.reason,
            'reason',
            SettingsFailureReason.levelInUse,
          ),
        ),
      );
      // El nombre sí se le puede cambiar.
      await team.renameLevel(level.id, '$levelName (cambiado)');
      expect((await team.sheet()).levelName(level.id), '$levelName (cambiado)');
      await team.renameLevel(level.id, levelName);
      // Y de sitio: con otro nivel al lado, se cambian el puesto y vuelven a como estaban.
      const otherName = 'Otro nivel de prueba';
      await team.addLevel(otherName);
      Future<List<String>> levelOrder() async => [
        for (final each in (await team.sheet()).levels) each.id,
      ];
      final order = await levelOrder();
      final other = (await team.sheet()).levels.firstWhere(
        (each) => each.name == otherName,
      );
      try {
        final at = order.indexOf(level.id);
        final step = at == order.length - 1 ? -1 : 1;
        await team.moveLevel(level.id, step);
        final swapped = [...order]
          ..[at] = order[at + step]
          ..[at + step] = level.id;
        expect(await levelOrder(), swapped);
        await team.moveLevel(level.id, -step);
        expect(await levelOrder(), order);
      } finally {
        await team.removeLevel(other.id);
      }

      // Los servicios que hace: se le marca uno desde su ficha, el catálogo lo dice, y se
      // le quita.
      final catalog = CatalogApiGateway(client);
      final offered = (await catalog.catalog()).services.firstWhere(
        (service) => service.active,
      );
      final had = await team.servicesOf(member.id);
      expect(
        await team.setServices(member.id, {...had, offered.id}),
        contains(offered.id),
      );
      expect(
        (await catalog.service(offered.id)).basics.professionalIds,
        contains(member.id),
      );
      expect(
        await team.setServices(member.id, {...had}..remove(offered.id)),
        isNot(contains(offered.id)),
      );

      // Su horario: como atiende, sigue el del centro sin que nadie se lo haya puesto.
      final schedule = await hours.schedule(member.id);
      final since = schedule.current!;
      expect(since.followsCenter, isTrue);
      expect(schedule.upcoming, isNull);
      // Un turno (o el de la vez anterior, que se vuelve a usar) y, con él, un horario
      // propio que rota cada dos semanas desde dentro de una.
      const morning = [OpeningSlot(opens: 9 * 60, closes: 13 * 60)];
      await hours.addShift(shiftName, morning);
      final shift = (await hours.shifts()).firstWhere(
        (shift) => shift.name == shiftName,
      );
      expect(shift.slots.single.opens, 9 * 60);
      final nextWeek = DateTime(
        schedule.today.year,
        schedule.today.month,
        schedule.today.day + 7,
      );
      final own = StaffPattern(
        from: nextWeek,
        cycleWeeks: 2,
        days: {(1, 1): shift.id, (2, 3): shift.id},
      );
      await hours.assign(member.id, own);
      final changed = await hours.schedule(member.id);
      expect(changed.current!.followsCenter, isTrue);
      expect(changed.upcoming!.sameAs(own), isTrue);
      expect(changed.upcoming!.from, nextWeek);
      // El turno ya está en el horario de alguien: no se puede quitar, pero sí cambiar.
      await expectLater(
        hours.removeShift(shift.id),
        throwsA(
          isA<SettingsFailure>().having(
            (failure) => failure.reason,
            'reason',
            SettingsFailureReason.shiftInUse,
          ),
        ),
      );
      await hours.saveShift(shift.id, shiftName, const [
        OpeningSlot(opens: 10 * 60, closes: 14 * 60),
      ]);
      expect(
        (await hours.shifts())
            .firstWhere((changed) => changed.id == shift.id)
            .slots
            .single
            .opens,
        10 * 60,
      );
      // Vuelve al del centro desde el mismo día que antes: queda como estaba, y el
      // turno ya se puede quitar.
      await hours.assign(member.id, StaffPattern.center(from: since.from));
      final restored = await hours.schedule(member.id);
      expect(restored.current!.followsCenter, isTrue);
      expect(restored.upcoming, isNull);
      await hours.removeShift(shift.id);
      expect(
        (await hours.shifts()).map((shift) => shift.name),
        isNot(contains(shiftName)),
      );

      // Ausencias y cambios: unas vacaciones a tres meses vista (más allá de lo que deja
      // mirar el cuadrante) y un rato de más; se ven, y al quitarlas no queda nada.
      expect((await hours.exceptions(member.id)).upcoming, isEmpty);
      final away = DateTime(
        schedule.today.year,
        schedule.today.month,
        schedule.today.day + 90,
      );
      await hours.addException(
        member.id,
        StaffExceptionData(
          from: away,
          to: DateTime(away.year, away.month, away.day + 6),
          kind: StaffExceptionKind.vacation,
          reason: 'Prueba',
        ),
      );
      await hours.addException(
        member.id,
        StaffExceptionData(
          from: nextWeek,
          to: nextWeek,
          kind: StaffExceptionKind.extraHours,
          extra: const OpeningSlot(opens: 20 * 60, closes: 21 * 60),
        ),
      );
      final noted = (await hours.exceptions(member.id)).upcoming;
      expect(noted.map((exception) => exception.data.kind), [
        StaffExceptionKind.extraHours,
        StaffExceptionKind.vacation,
      ]);
      expect(noted.first.data.extra!.opens, 20 * 60);
      expect(noted.last.data.from, away);
      expect(noted.last.data.reason, 'Prueba');
      // Un cambio de turno sin decir a cuál no vale.
      await expectLater(
        hours.addException(
          member.id,
          StaffExceptionData(
            from: nextWeek,
            to: nextWeek,
            kind: StaffExceptionKind.shiftChange,
          ),
        ),
        throwsA(isA<SettingsFailure>()),
      );
      for (final exception in noted) {
        await hours.removeException(exception.id);
      }
      expect((await hours.exceptions(member.id)).upcoming, isEmpty);

      // Un PIN propio vale; el de otra persona, no.
      await team.setPin(member.id, '918273');
      expect((await team.sheet()).byId(member.id)!.pinSet, isTrue);
      await expectLater(
        team.setPin(member.id, pins['Valeria Quispe'] as String),
        throwsA(
          isA<SettingsFailure>().having(
            (failure) => failure.reason,
            'reason',
            SettingsFailureReason.pinTaken,
          ),
        ),
      );

      // Para administrar hace falta un correo.
      await expectLater(
        team.save(
          member.id,
          const TeamMemberData(
            fullName: name,
            roles: {TeamRole.professional, TeamRole.admin},
            clinicalPermission: true,
            schedulingPermission: true,
            chargingPermission: false,
            active: true,
          ),
        ),
        throwsA(
          isA<SettingsFailure>().having(
            (failure) => failure.reason,
            'reason',
            SettingsFailureReason.invalid,
          ),
        ),
      );

      // A quien tiene citas por delante no se la puede quitar de atender.
      final busy = <String>[];
      for (final other in before.working) {
        if (!other.data.attends || other.id == member.id) {
          continue;
        }
        try {
          await team.save(other.id, other.data.withActive(active: false));
          // No tenía citas: se deja como estaba.
          await team.save(other.id, other.data);
        } on SettingsFailure catch (failure) {
          expect(failure.reason, SettingsFailureReason.hasAppointments);
          busy.add(other.data.fullName);
          break;
        }
      }
      expect(
        busy,
        isNotEmpty,
        reason: 'ninguna profesional de ejemplo tiene citas por delante',
      );
    } finally {
      // Sin citas, sí: deja de trabajar aquí y la prueba no deja a nadie de más.
      await team.save(member.id, data.withActive(active: false));
      // Y con ella fuera, su nivel ya se puede quitar.
      final level = levelId;
      if (level != null) {
        await team.removeLevel(level);
      }
    }
    final after = await team.sheet();
    expect(after.byId(member.id)!.data.active, isFalse);
    expect(after.levels.map((level) => level.name), isNot(contains(levelName)));
    expect(
      after.working.length,
      before.working.length - (earlier?.data.active ?? false ? 1 : 0),
    );
  });

  test('una administradora cambia el catálogo: categorías, un servicio y un producto', () async {
    final client = await session('Valeria Quispe');
    final catalog = CatalogApiGateway(client);
    const mark = 'Prueba del frontal';
    final before = await catalog.catalog();
    // El catálogo de ejemplo: categorías de los dos tipos, servicios con precio y quien
    // atiende.
    expect(
      before.categoriesOf(CatalogKind.service).map((c) => c.name),
      contains('Faciales'),
    );
    expect(before.categoriesOf(CatalogKind.product), isNotEmpty);
    expect(before.professionals.length, greaterThanOrEqualTo(3));

    // Guardar lo esencial de un servicio conserva todo lo demás que tenga: este lleva
    // cabina, equipo, limpieza y lo que se firma antes de empezar.
    final laser = before.services.firstWhere(
      (service) => service.name.startsWith('Depilación láser'),
    );
    final full = await client.send(
      (api) => api.getAppCatalogApi().getService(id: laser.id),
    );
    expect(full.roomIds, isNotEmpty);
    expect(full.equipmentIds, isNotEmpty);
    final sheet = await catalog.service(laser.id);
    try {
      final changed = await catalog.saveService(
        laser.id,
        ServiceBasics(
          name: sheet.basics.name,
          categoryId: sheet.basics.categoryId,
          price: sheet.basics.price! + 5,
          durationMinutes: sheet.basics.durationMinutes,
          professionalIds: sheet.basics.professionalIds,
          note: 'Nota de la prueba',
          active: true,
        ),
      );
      expect(changed.basics.price, sheet.basics.price! + 5);
      final after = await client.send(
        (api) => api.getAppCatalogApi().getService(id: laser.id),
      );
      expect(after.internalDescription, 'Nota de la prueba');
      expect(after.roomIds, full.roomIds);
      expect(after.equipmentIds, full.equipmentIds);
      expect(after.cleanupMinutes, full.cleanupMinutes);
      expect(after.consentTemplateId, full.consentTemplateId);
      expect(after.photosPolicy, full.photosPolicy);
      expect(after.registrationLevel, full.registrationLevel);
      expect(after.depositType, full.depositType);
      expect(after.taxTypeId, full.taxTypeId);
      expect(after.sortOrder, full.sortOrder);
    } finally {
      await catalog.saveService(laser.id, sheet.basics);
    }
    expect((await catalog.service(laser.id)).basics, sheet.basics);

    // Una categoría propia (o la de la vez anterior, que se vuelve a usar) con un
    // servicio dentro: mientras se ofrezca, la categoría no se puede quitar.
    await catalog.addCategory(CatalogKind.service, mark);
    final category = (await catalog.catalog())
        .categoriesOf(CatalogKind.service)
        .firstWhere((category) => category.name == mark);
    final basics = ServiceBasics(
      name: 'Servicio de prueba',
      categoryId: category.id,
      price: 42.5,
      durationMinutes: 30,
      professionalIds: {before.professionals.first.id},
      active: true,
    );
    final earlier = before.services
        .where((service) => service.name == basics.name)
        .firstOrNull;
    final service = earlier == null
        ? await catalog.addService(basics)
        : await catalog.saveService(earlier.id, basics);
    expect(service.basics, basics);
    expect(service.needsDuration, isTrue);
    await expectLater(
      catalog.removeCategory(category.id),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.categoryInUse,
        ),
      ),
    );
    // Otro con el mismo nombre en la misma categoría no vale.
    await expectLater(
      catalog.addService(basics),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.catalogNameTaken,
        ),
      ),
    );
    await catalog.renameCategory(category.id, '$mark (cambiada)');
    await catalog.renameCategory(category.id, mark);

    // Variantes: una con su duración y su precio y otra que hereda los del servicio.
    var varied = await catalog.saveVariants(service.id, const [
      ServiceVariant(name: 'Corta', durationMinutes: 20, price: 30),
      ServiceVariant(name: 'Larga'),
    ]);
    expect(varied.variantNames, unorderedEquals(['Corta', 'Larga']));
    final short = varied.variants.firstWhere((v) => v.name == 'Corta');
    final long = varied.variants.firstWhere((v) => v.name == 'Larga');
    expect(short.durationMinutes, 20);
    expect(short.price, 30);
    expect(long.price, isNull);
    // A una le falta su duración: sigue haciendo falta la del servicio.
    expect(varied.needsDuration, isTrue);
    // Quitar una la retira; añadirla otra vez, aunque se escriba distinto, la recupera.
    varied = await catalog.saveVariants(service.id, [long]);
    expect(varied.variantNames, ['Larga']);
    varied = await catalog.saveVariants(service.id, [
      long,
      const ServiceVariant(name: 'corta', durationMinutes: 25),
    ]);
    expect(varied.variants.firstWhere((v) => v.name == 'corta').id, short.id);
    varied = await catalog.saveVariants(service.id, const []);
    expect(varied.variants, isEmpty);

    // Otro precio para un nivel y para una persona; vaciarlos lo deja como estaba.
    final team = TeamApiGateway(client);
    await team.addLevel('Nivel de prueba');
    final level = (await team.sheet()).levels.firstWhere(
      (level) => level.name == 'Nivel de prueba',
    );
    try {
      final person = basics.professionalIds.single;
      final priced = await catalog.savePrices(
        service.id,
        levelPrices: {level.id: 50},
        professionalPrices: {person: 60.5},
      );
      expect(priced.levelPrices, {level.id: 50.0});
      expect(priced.professionalPrices, {person: 60.5});
      // Los precios no tocan lo esencial, ni lo esencial los precios.
      expect(priced.basics, basics);
      final again = await catalog.saveService(service.id, basics);
      expect(again.professionalPrices, {person: 60.5});
      final cleared = await catalog.savePrices(
        service.id,
        levelPrices: const {},
        professionalPrices: const {},
      );
      expect(cleared.levelPrices, isEmpty);
      expect(cleared.professionalPrices, isEmpty);
    } finally {
      await team.removeLevel(level.id);
    }

    // Tiempos: pasa a ir por fases, con limpieza y días entre sesiones. Entonces lo que
    // dura es lo que suman, y deja de tener una duración propia.
    const phased = ServiceTiming(
      phases: [
        ServicePhase(kind: PhaseKind.work, minutes: 20),
        ServicePhase(kind: PhaseKind.wait, minutes: 15),
        ServicePhase(kind: PhaseKind.work, minutes: 10),
      ],
      cleanupMinutes: 5,
      cleanupBusy: true,
      minDaysBetween: 7,
    );
    var timed = await catalog.saveTiming(service.id, phased);
    expect(timed.timing, phased);
    expect(timed.phasedMinutes, 45);
    expect(timed.basics.durationMinutes, isNull);
    expect(timed.needsDuration, isFalse);
    // Empezar esperando no vale.
    await expectLater(
      catalog.saveTiming(
        service.id,
        const ServiceTiming(
          phases: [
            ServicePhase(kind: PhaseKind.wait, minutes: 10),
            ServicePhase(kind: PhaseKind.work, minutes: 10),
          ],
          cleanupMinutes: 0,
          cleanupBusy: false,
          minDaysBetween: null,
        ),
      ),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      ),
    );
    // Vuelve a ir de un tirón: se queda durando lo que sumaban sus fases.
    const plain = ServiceTiming(
      phases: [],
      cleanupMinutes: 0,
      cleanupBusy: false,
      minDaysBetween: null,
    );
    timed = await catalog.saveTiming(service.id, plain);
    expect(timed.timing, plain);
    expect(timed.basics.durationMinutes, 45);

    // Adelanto: un porcentaje, un importe y ninguno.
    var paid = await catalog.saveDeposit(
      service.id,
      const ServiceDeposit(kind: DepositKind.percent, value: 30),
    );
    expect(
      paid.deposit,
      const ServiceDeposit(kind: DepositKind.percent, value: 30),
    );
    paid = await catalog.saveDeposit(
      service.id,
      const ServiceDeposit(kind: DepositKind.fixed, value: 10.5),
    );
    expect(
      paid.deposit,
      const ServiceDeposit(kind: DepositKind.fixed, value: 10.5),
    );
    // Más del cien por cien no vale, y lo que había se queda.
    await expectLater(
      catalog.saveDeposit(
        service.id,
        const ServiceDeposit(kind: DepositKind.percent, value: 150),
      ),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      ),
    );
    expect((await catalog.service(service.id)).deposit.value, 10.5);
    paid = await catalog.saveDeposit(service.id, ServiceDeposit.none);
    expect(paid.deposit, ServiceDeposit.none);

    // Deja de ofrecerse, y entonces su categoría ya se puede quitar.
    await catalog.saveService(service.id, basics.withActive(active: false));
    await catalog.removeCategory(category.id);

    // Y un producto, en su propia categoría de productos.
    await catalog.addCategory(CatalogKind.product, mark);
    final shelf = (await catalog.catalog())
        .categoriesOf(CatalogKind.product)
        .firstWhere((category) => category.name == mark);
    final data = ProductData(
      name: 'Producto de prueba',
      categoryId: shelf.id,
      price: 19.9,
      active: true,
    );
    final old = before.products
        .where((product) => product.data.name == data.name)
        .firstOrNull;
    final product = old == null
        ? await catalog.addProduct(data)
        : await catalog.saveProduct(old.id, data);
    expect(product.data, data);
    await catalog.saveProduct(product.id, data.withActive(active: false));
    await catalog.removeCategory(shelf.id);

    final end = await catalog.catalog();
    expect(
      end.categories.map((category) => category.name),
      isNot(contains(mark)),
    );
    expect(
      end.services.where((service) => service.active).length,
      before.services.where((service) => service.active).length,
    );
  });

  test('una administradora cambia los documentos del centro', () async {
    final client = await session('Valeria Quispe');
    final documents = DocumentsApiGateway(client, BranchDirectory(client));
    const ownName = 'Consentimiento de prueba';
    const copiedName = 'Toxina botulínica';
    var now = await documents.templates();

    // El centro de ejemplo tiene su política publicada, y la plataforma su biblioteca.
    final policy = now.of(TemplateKind.privacyPolicy).first;
    expect(policy.active, isTrue);
    expect(policy.current, isNotNull);
    expect(policy.current!.publishedOn, isNotNull);
    expect(
      now.library.where((text) => text.kind == TemplateKind.consent),
      isNotEmpty,
    );

    // Uno propio: nace como borrador (o se recupera el de la vez anterior).
    var own = now.all.where((t) => t.name == ownName).firstOrNull;
    if (own == null) {
      final id = await documents.create(
        TemplateKind.consent,
        ownName,
        const TemplateContent(body: 'Primero.'),
      );
      now = await documents.templates();
      own = now.byId(id)!;
      expect(own.current, isNull);
      expect(own.draft!.content.body, 'Primero.');
      expect(own.draft!.number, 1);
    } else if (!own.active) {
      await documents.update(own.id, name: ownName, active: true);
    }
    // Dos documentos de una clase no comparten nombre.
    await expectLater(
      documents.create(
        TemplateKind.consent,
        ownName,
        const TemplateContent(body: 'Otro.'),
      ),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.templateNameTaken,
        ),
      ),
    );

    // Se cambia en el borrador y se publica: es una versión nueva, con su día.
    final body =
        'Yo, {{client.fullName}}, acepto. ${DateTime.now().millisecondsSinceEpoch}';
    final previous = own.current?.number ?? 0;
    await documents.saveDraft(own.id, TemplateContent(body: body));
    now = await documents.templates();
    expect(now.byId(own.id)!.draft!.content.body, body);
    expect(now.byId(own.id)!.current?.number ?? 0, previous);
    await documents.publish(own.id);
    now = await documents.templates();
    own = now.byId(own.id)!;
    expect(own.draft, isNull);
    expect(own.current!.content.body, body);
    expect(own.current!.number, greaterThan(previous));
    expect(own.current!.publishedOn, isNotNull);
    expect(own.pendingChanges, isFalse);

    // De la biblioteca: la primera vez se copia; después ya no se ofrece.
    if (now.all.every((t) => t.name != copiedName)) {
      final start = now
          .startingPoints(TemplateKind.consent)
          .firstWhere((text) => text.name == copiedName);
      final id = await documents.copy(start.id);
      now = await documents.templates();
      expect(now.byId(id)!.name, copiedName);
      expect(now.byId(id)!.current, isNull);
      expect(
        now.byId(id)!.draft!.content.body,
        contains('{{client.fullName}}'),
      );
    }
    expect(
      now.startingPoints(TemplateKind.consent).map((text) => text.name),
      isNot(contains(copiedName)),
    );

    // El consentimiento que piden los servicios de láser no se deja de usar.
    final needed = now.all.firstWhere(
      (t) => t.name == 'Consentimiento de depilación láser',
    );
    await expectLater(
      documents.update(needed.id, name: needed.name, active: false),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.templateInUse,
        ),
      ),
    );
    expect((await documents.templates()).byId(needed.id)!.active, isTrue);

    // Un cuestionario: sus preguntas van y vuelven tal cual, con su identificador.
    const questionsName = 'Preguntas de prueba';
    final health = now.of(TemplateKind.healthQuestionnaire).first;
    expect(health.current!.content.questions, isNotEmpty);
    var asked = now.all.where((t) => t.name == questionsName).firstOrNull;
    final content = TemplateContent(
      body: 'Antes de empezar. ${DateTime.now().millisecondsSinceEpoch}',
      questions: const [
        TemplateQuestion(
          id: 'retinol',
          text: '¿Usa retinol?',
          kind: AnswerKind.yesNo,
          alertOn: [TemplateQuestion.yes],
          required: true,
        ),
        TemplateQuestion(
          id: 'skin',
          text: '¿Cómo reacciona su piel al sol?',
          kind: AnswerKind.choice,
          options: ['Se quema', 'No se quema'],
          alertOn: ['Se quema'],
        ),
        TemplateQuestion(
          id: 'notes',
          text: '¿Algo más?',
          kind: AnswerKind.text,
        ),
      ],
    );
    if (asked == null) {
      final id = await documents.create(
        TemplateKind.treatmentQuestions,
        questionsName,
        content,
      );
      asked = (await documents.templates()).byId(id)!;
    } else {
      if (!asked.active) {
        await documents.update(asked.id, name: questionsName, active: true);
      }
      await documents.saveDraft(asked.id, content);
    }
    await documents.publish(asked.id);
    now = await documents.templates();
    expect(now.byId(asked.id)!.current!.content, content);
    expect(now.byId(asked.id)!.kind, TemplateKind.treatmentQuestions);
    // De elegir, con una sola opción no vale.
    await expectLater(
      documents.saveDraft(
        asked.id,
        const TemplateContent(
          questions: [
            TemplateQuestion(
              id: 'one',
              text: '¿Cuál?',
              kind: AnswerKind.choice,
              options: ['Única'],
            ),
          ],
        ),
      ),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      ),
    );
    // El cuestionario de salud lo piden los servicios de láser: no se deja de usar.
    await expectLater(
      documents.update(health.id, name: health.name, active: false),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.templateInUse,
        ),
      ),
    );

    // Los de prueba se dejan de usar: el centro queda como estaba.
    for (final name in [ownName, copiedName, questionsName]) {
      final template = now.all.firstWhere((t) => t.name == name);
      await documents.update(template.id, name: name, active: false);
    }
    now = await documents.templates();
    expect(now.all.firstWhere((t) => t.name == ownName).active, isFalse);
    expect(now.all.firstWhere((t) => t.name == copiedName).active, isFalse);
  });

  test('una administradora cambia las notas de sesión y los motivos para saltarse un paso', () async {
    final client = await session('Valeria Quispe');
    final notes = SessionNotesApiGateway(client);
    final skips = SkipReasonsApiGateway(client);
    const noteName = 'Notas de prueba';
    const reason = 'Motivo de prueba';

    // El centro de ejemplo tiene la plantilla del láser, con un campo de cada clase.
    var all = await notes.templates();
    final laser = all.firstWhere((t) => t.data.name == 'Sesión de láser');
    expect(
      laser.data.fields.map((field) => field.kind).toSet(),
      NoteFieldKind.values.toSet(),
    );

    // Una de prueba: sus campos van y vuelven tal cual, en su orden.
    final data = NoteTemplateData(
      name: noteName,
      fields: [
        const NoteField(
          label: 'Zona',
          kind: NoteFieldKind.text,
          required: true,
        ),
        NoteField(
          label: 'Pases ${DateTime.now().millisecondsSinceEpoch}',
          kind: NoteFieldKind.number,
        ),
        const NoteField(
          label: 'Fototipo',
          kind: NoteFieldKind.select,
          options: ['I', 'II', 'III'],
        ),
        const NoteField(label: 'Gel', kind: NoteFieldKind.productLot),
      ],
    );
    var mine = all.where((t) => t.data.name == noteName).firstOrNull;
    if (mine == null) {
      await notes.create(data);
    } else {
      await notes.update(mine.id, data, active: true);
    }
    all = await notes.templates();
    mine = all.firstWhere((t) => t.data.name == noteName);
    expect(mine.active, isTrue);
    expect(mine.data, data);
    // Dos plantillas no comparten nombre, y dos campos tampoco.
    await expectLater(
      notes.create(data),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.templateNameTaken,
        ),
      ),
    );
    await expectLater(
      notes.update(
        mine.id,
        const NoteTemplateData(
          name: noteName,
          fields: [
            NoteField(label: 'Zona', kind: NoteFieldKind.text),
            NoteField(label: 'zona', kind: NoteFieldKind.number),
          ],
        ),
        active: true,
      ),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      ),
    );
    // Se deja de usar: el centro queda como estaba.
    await notes.update(mine.id, data, active: false);
    all = await notes.templates();
    expect(all.firstWhere((t) => t.id == mine!.id).active, isFalse);
    expect(all.firstWhere((t) => t.id == mine!.id).data, data);

    // Los motivos: los de ejemplo, cada uno en su paso.
    var offered = await skips.reasons();
    expect(
      offered
          .firstWhere(
            (r) => r.description == 'Lo contestó en su visita anterior',
          )
          .step,
      SkipStep.healthQuestionnaire,
    );
    expect(
      offered.firstWhere((r) => r.description == 'La clienta tenía prisa').step,
      SkipStep.any,
    );
    // Si quedó de una vez anterior que falló, se quita antes.
    for (final left in offered.where((r) => r.description.startsWith(reason))) {
      await skips.remove(left.id);
    }
    await skips.add(SkipStep.sessionNotes, reason);
    offered = await skips.reasons();
    final added = offered.firstWhere((r) => r.description == reason);
    expect(added.step, SkipStep.sessionNotes);
    // En un paso no se repite; en otro sí puede estar.
    await expectLater(
      skips.add(SkipStep.sessionNotes, reason),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.skipReasonTaken,
        ),
      ),
    );
    await skips.rename(added.id, '$reason (otro)');
    offered = await skips.reasons();
    expect(
      offered.firstWhere((r) => r.id == added.id).description,
      '$reason (otro)',
    );
    await skips.rename(added.id, reason);
    // Quitarlo deja de ofrecerlo, y añadirlo otra vez recupera el mismo.
    await skips.remove(added.id);
    expect((await skips.reasons()).any((r) => r.id == added.id), isFalse);
    await skips.add(SkipStep.sessionNotes, reason);
    expect(
      (await skips.reasons()).firstWhere((r) => r.description == reason).id,
      added.id,
    );
    await skips.remove(added.id);
    expect(
      (await skips.reasons()).map((r) => r.description),
      isNot(contains(reason)),
    );
  });

  test('una administradora dice qué pide un servicio', () async {
    final client = await session('Valeria Quispe');
    final catalog = CatalogApiGateway(client);
    final documents = DocumentsApiGateway(client, BranchDirectory(client));
    final notes = SessionNotesApiGateway(client);
    final templates = await documents.templates();
    String template(String name) =>
        templates.all.firstWhere((t) => t.name == name).id;

    // El láser del centro de ejemplo pide consentimiento, y con él registro completo.
    final listed = await catalog.catalog();
    final laser = listed.services.firstWhere(
      (service) =>
          service.active && service.name.toLowerCase().contains('láser'),
    );
    final laserAsks = (await catalog.service(laser.id)).requirements;
    expect(laserAsks.consentId, template('Consentimiento de depilación láser'));
    expect(laserAsks.registration, RegistrationLevel.full);
    expect(laserAsks.healthQuestionnaire, isTrue);

    // En el de prueba, que no se ofrece, se pone y se quita todo.
    final probe = listed.services.firstWhere(
      (service) => service.name == 'Servicio de prueba',
    );
    final before = await catalog.service(probe.id);
    final asked = ServiceRequirements(
      registration: RegistrationLevel.basic,
      photos: PhotosPolicy.required,
      consentId: template('Consentimiento de depilación láser'),
      questionsId: template('Preguntas del láser'),
      notesId: (await notes.templates())
          .firstWhere((t) => t.data.name == 'Sesión de láser')
          .id,
    );
    var saved = await catalog.saveRequirements(probe.id, asked);
    // Queda con lo que arrastran el consentimiento y las preguntas.
    expect(saved.requirements, asked.settled);
    expect(saved.requirements.registration, RegistrationLevel.full);
    expect(saved.requirements.healthQuestionnaire, isTrue);
    expect((await catalog.service(probe.id)).requirements, asked.settled);
    // Lo demás del servicio no se ha movido.
    expect(saved.basics.name, before.basics.name);
    expect(saved.basics.price, before.basics.price);
    expect(saved.roomIds, before.roomIds);
    expect(saved.timing.minDaysBetween, before.timing.minDaysBetween);

    // Un documento que no se usa no se puede pedir.
    await expectLater(
      catalog.saveRequirements(
        probe.id,
        ServiceRequirements(consentId: template('Toxina botulínica')),
      ),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      ),
    );

    // Se le quita todo: queda como estaba.
    saved = await catalog.saveRequirements(probe.id, before.requirements);
    expect(saved.requirements, before.requirements);
    expect((await catalog.service(probe.id)).requirements, before.requirements);
  });

  test('una administradora cambia las reglas de citas y la vigencia del cuestionario', () async {
    final client = await session('Valeria Quispe');
    final rules = CenterRulesApiGateway(client);
    final before = await rules.bookingRules();
    expect(BookingRules.slotSteps, contains(before.slotMinutes));
    expect(before.valid, isTrue);

    // Se cambia todo a la vez y vuelve tal cual.
    final changed = BookingRules(
      slotMinutes: before.slotMinutes == 30 ? 20 : 30,
      lateCancellationHours: 36,
      depositHoldHours: 12,
      noShowEnabled: true,
      noShow: const NoShowRule(
        count: 3,
        months: 4,
        kind: NoShowDepositKind.percent,
        value: 25,
      ),
      remindersEnabled: !before.remindersEnabled,
      reminderMinute: 18 * 60 + 30,
    );
    expect(await rules.saveBookingRules(changed), changed);
    expect(await rules.bookingRules(), changed);
    // Un importe con céntimos también.
    final fixed = BookingRules(
      slotMinutes: changed.slotMinutes,
      lateCancellationHours: 0,
      depositHoldHours: 720,
      noShowEnabled: true,
      noShow: const NoShowRule(
        count: 1,
        months: 60,
        kind: NoShowDepositKind.fixed,
        value: 20.5,
      ),
      remindersEnabled: true,
      reminderMinute: 0,
    );
    expect(await rules.saveBookingRules(fixed), fixed);
    // Encendida, la regla por faltas necesita sus datos.
    await expectLater(
      rules.saveBookingRules(
        BookingRules(
          slotMinutes: fixed.slotMinutes,
          lateCancellationHours: 24,
          depositHoldHours: 24,
          noShowEnabled: true,
          noShow: const NoShowRule(),
          remindersEnabled: true,
          reminderMinute: 600,
        ),
      ),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      ),
    );
    expect(await rules.bookingRules(), fixed);
    // El centro queda como estaba.
    expect(await rules.saveBookingRules(before), before);

    final months = await rules.questionnaireMonths();
    expect(validQuestionnaireMonths(months), isTrue);
    expect(
      await rules.saveQuestionnaireMonths(months == 18 ? 6 : 18),
      isNot(months),
    );
    await expectLater(
      rules.saveQuestionnaireMonths(0),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      ),
    );
    expect(await rules.saveQuestionnaireMonths(months), months);
    expect(await rules.questionnaireMonths(), months);
  });

  test(
    'una administradora cambia los textos de los mensajes a la clienta',
    () async {
      final client = await session('Valeria Quispe');
      final messages = MessagesApiGateway(client);
      final before = await messages.messages();
      // Solo los que se envían: el recordatorio y el cambio de cita por los dos canales y,
      // por correo, los demás.
      expect(
        {for (final message in before) (message.kind, message.channel)},
        {
          (MessageKind.appointmentReminder, MessageChannel.email),
          (MessageKind.appointmentReminder, MessageChannel.whatsapp),
          (MessageKind.rescheduleNotice, MessageChannel.email),
          (MessageKind.rescheduleNotice, MessageChannel.whatsapp),
          (MessageKind.receiptDelivery, MessageChannel.email),
          (MessageKind.signedDocument, MessageChannel.email),
        },
      );

      Future<CenterMessage> read(CenterMessage message) async =>
          (await messages.messages()).singleWhere(
            (m) => m.kind == message.kind && m.channel == message.channel,
          );

      final invalid = throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      );

      for (final message in before) {
        final email = message.channel == MessageChannel.email;
        expect(message.text.flawFor(message.kind, message.channel), isNull);

        // Todos los datos que la app ofrece para ese mensaje los acepta el servidor.
        final every = MessageText(
          subject: email ? 'Prueba del frontal: {{center.name}}' : '',
          body: [
            'Prueba del frontal.',
            for (final field in message.kind.fieldsFor(message.channel))
              field.token,
          ].join(' '),
        );
        await messages.save(message.kind, message.channel, every);
        final saved = await read(message);
        expect(saved.custom, isTrue);
        expect(saved.text, every);

        // Lo que la app no deja guardar, el servidor tampoco.
        await expectLater(
          messages.save(
            message.kind,
            message.channel,
            MessageText(subject: every.subject, body: 'Hola, {{cliente}}'),
          ),
          invalid,
        );
        await expectLater(
          messages.save(
            message.kind,
            message.channel,
            MessageText(
              subject: every.subject,
              body: 'Hola, {{client.firstName}',
            ),
          ),
          invalid,
        );
        if (!message.kind.aboutAppointment) {
          await expectLater(
            messages.save(
              message.kind,
              message.channel,
              MessageText(subject: every.subject, body: '{{services}}'),
            ),
            invalid,
          );
        }
        expect((await read(message)).text, every);

        // Queda como estaba: con su texto, o de vuelta al propuesto.
        if (message.custom) {
          await messages.save(message.kind, message.channel, message.text);
        } else {
          await messages.reset(message.kind, message.channel);
        }
        final restored = await read(message);
        expect(restored.custom, message.custom);
        expect(restored.text, message.text);
      }
    },
  );

  test('una administradora cambia los espacios y las máquinas, y un servicio los usa', () async {
    final client = await session('Valeria Quispe');
    final resources = ResourcesApiGateway(client, BranchDirectory(client));
    final catalog = CatalogApiGateway(client);
    const roomName = 'Espacio de prueba';
    const machineName = 'Equipo de prueba';
    final before = await resources.resources();
    // El centro de ejemplo tiene cabinas y una máquina.
    expect(before.rooms, isNotEmpty);
    expect(before.equipment, isNotEmpty);

    // Se añaden (o se vuelven a usar los de la vez anterior) y se renombran.
    await resources.add(ResourceKind.room, roomName);
    await resources.add(ResourceKind.equipment, machineName);
    var now = await resources.resources();
    final room = now.rooms.firstWhere((r) => r.name == roomName);
    final machine = now.equipment.firstWhere((e) => e.name == machineName);
    // Lo nuevo va al final.
    expect(now.rooms.last.id, room.id);
    // Y se le cambia el sitio: sube uno y vuelve al final.
    await resources.move(ResourceKind.room, room.id, -1);
    now = await resources.resources();
    expect(now.rooms[now.rooms.length - 2].id, room.id);
    await resources.move(ResourceKind.room, room.id, 1);
    now = await resources.resources();
    expect(now.rooms.last.id, room.id);
    await resources.rename(ResourceKind.room, room.id, '$roomName (otro)');
    now = await resources.resources();
    expect(now.rooms.last.name, '$roomName (otro)');
    await resources.rename(ResourceKind.room, room.id, roomName);
    // Dos espacios no comparten nombre.
    await expectLater(
      resources.rename(ResourceKind.room, room.id, before.rooms.first.name),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.resourceNameTaken,
        ),
      ),
    );

    // Un servicio pasa a poder hacerse también ahí, y a necesitar ese equipo.
    final listed = await catalog.catalog();
    expect(listed.resources.rooms.map((r) => r.id), contains(room.id));
    final laser = listed.services.firstWhere(
      (service) => service.name.startsWith('Depilación láser'),
    );
    final sheet = await catalog.service(laser.id);
    expect(sheet.roomIds, isNotEmpty);
    try {
      final using = await catalog.saveResources(
        laser.id,
        roomIds: {...sheet.roomIds, room.id},
        equipmentIds: {...sheet.equipmentIds, machine.id},
      );
      expect(using.roomIds, contains(room.id));
      expect(using.equipmentIds, contains(machine.id));
      // Lo demás del servicio sigue igual.
      expect(using.basics, sheet.basics);
      expect(using.timing, sheet.timing);
      // El equipo que necesita no se puede retirar. El espacio sí: le quedan otros.
      await expectLater(
        resources.remove(ResourceKind.equipment, machine.id),
        throwsA(
          isA<SettingsFailure>().having(
            (failure) => failure.reason,
            'reason',
            SettingsFailureReason.resourceInUse,
          ),
        ),
      );
      // Si fuera su único espacio, tampoco.
      await catalog.saveResources(
        laser.id,
        roomIds: {room.id},
        equipmentIds: using.equipmentIds,
      );
      await expectLater(
        resources.remove(ResourceKind.room, room.id),
        throwsA(
          isA<SettingsFailure>().having(
            (failure) => failure.reason,
            'reason',
            SettingsFailureReason.resourceInUse,
          ),
        ),
      );
    } finally {
      await catalog.saveResources(
        laser.id,
        roomIds: sheet.roomIds,
        equipmentIds: sheet.equipmentIds,
      );
    }
    final restored = await catalog.service(laser.id);
    expect(restored.roomIds, sheet.roomIds);
    expect(restored.equipmentIds, sheet.equipmentIds);

    // Un bloqueo de tres horas dentro de un mes, con las horas de la sede: va y vuelve sin
    // moverse, sea cual sea la zona horaria de la tablet.
    final today = (await resources.blocks()).today;
    final from = DateTime(today.year, today.month, today.day + 30, 9);
    final to = DateTime(today.year, today.month, today.day + 30, 12);
    await resources.block(
      ResourceBlockData(
        kind: ResourceKind.room,
        resourceId: room.id,
        from: from,
        to: to,
        reason: 'Prueba',
      ),
    );
    final mine = (await resources.blocks()).upcoming
        .where((block) => block.data.resourceId == room.id)
        .toList();
    expect(mine.length, 1);
    expect(mine.single.data.from, from);
    expect(mine.single.data.to, to);
    expect(mine.single.data.kind, ResourceKind.room);
    expect(mine.single.data.reason, 'Prueba');
    // Acabar antes de empezar no vale.
    await expectLater(
      resources.block(
        ResourceBlockData(
          kind: ResourceKind.room,
          resourceId: room.id,
          from: to,
          to: from,
        ),
      ),
      throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      ),
    );
    // Las citas que quedan encima se miran en los días del bloqueo, aunque sean muchos:
    // el servidor acepta 62 de una vez y se le pide por tramos. En la cabina de prueba no
    // hay ninguna.
    final review = ScheduleApiGateway(client, BranchDirectory(client));
    final onTheBlock = await review.affectedAppointmentsBetween(from, to);
    expect(
      await review.affectedAppointmentsBetween(
        today,
        DateTime(today.year, today.month, today.day + 200),
      ),
      greaterThanOrEqualTo(onTheBlock),
    );
    await resources.unblock(mine.single.id);
    expect(
      (await resources.blocks()).upcoming.where(
        (block) => block.data.resourceId == room.id,
      ),
      isEmpty,
    );

    // Ya nadie los necesita: se quitan, y el centro queda como estaba.
    await resources.remove(ResourceKind.room, room.id);
    await resources.remove(ResourceKind.equipment, machine.id);
    final end = await resources.resources();
    expect(
      end.rooms.map((r) => r.name),
      before.rooms.map((r) => r.name).where((name) => name != roomName),
    );
    expect(end.equipment.map((e) => e.name), isNot(contains(machineName)));
  });

  test('recepción no ve las fichas del equipo', () async {
    final team = TeamApiGateway(await session('Rosa Mendoza'));

    await expectLater(team.sheet(), throwsA(isA<SettingsFailure>()));
  });

  test('recepción no toca los datos del negocio', () async {
    final rosa = await session('Rosa Mendoza');
    final business = BusinessApiGateway(rosa, BranchDirectory(rosa));

    await expectLater(business.sheet(), throwsA(isA<SettingsFailure>()));
  });

  test(
    'una administradora cambia las reglas de caja y las deja como estaban',
    () async {
      final settings = await enter('Valeria Quispe');
      final before = await settings.rules();
      expect(before.valid, isTrue);

      try {
        final changed = CashRules(
          discountLimitPercent: before.discountLimitPercent == 12.5 ? 15 : 12.5,
          lateDeposit: before.lateDeposit == LateDepositPolicy.retain
              ? LateDepositPolicy.credit
              : LateDepositPolicy.retain,
          creditExpiryMonths: before.creditExpiryMonths == 6 ? null : 6,
        );
        expect(await settings.saveRules(changed), changed);
        expect(await settings.rules(), changed);

        // Lo que no vale, el servidor tampoco lo acepta, y no cambia nada.
        await expectLater(
          settings.saveRules(
            CashRules(
              discountLimitPercent: 101,
              lateDeposit: changed.lateDeposit,
              creditExpiryMonths: null,
            ),
          ),
          throwsA(isA<SettingsFailure>()),
        );
        expect(await settings.rules(), changed);
      } finally {
        await settings.saveRules(before);
      }
      expect(await settings.rules(), before);
    },
  );

  test(
    'una administradora acepta y deja de aceptar un método de pago',
    () async {
      final settings = await enter('Valeria Quispe');
      final before = await settings.methods();
      expect(before.where((method) => method.enabled), isNotEmpty);
      // Uno que se pueda apagar sin dejar al centro sin cobrar, o uno apagado.
      final method = before.lastWhere(
        (method) => !before.isLastEnabled(method),
      );

      try {
        await settings.setMethod(method.id, enabled: !method.enabled);
        final after = await settings.methods();
        expect(
          after.firstWhere((other) => other.id == method.id).enabled,
          !method.enabled,
        );
        // Los demás siguen igual y en el mismo orden.
        expect(
          [for (final other in after) other.id],
          [for (final other in before) other.id],
        );
      } finally {
        await settings.setMethod(method.id, enabled: method.enabled);
      }
      expect(
        (await settings.methods())
            .firstWhere((other) => other.id == method.id)
            .enabled,
        method.enabled,
      );
    },
  );

  test('una administradora dice la comisión de un método; al efectivo no se le pone', () async {
    final settings = await enter('Valeria Quispe');
    final before = await settings.methods();
    final method = before.firstWhere((method) => !method.cash);
    const fee = MethodFee(percent: 3.99, fixed: 0.3);

    try {
      await settings.setMethodFee(method.id, fee);
      final after = await settings.methods();
      expect(after.firstWhere((other) => other.id == method.id).fee, fee);
      // Ni se apaga ni cambia de sitio.
      expect(
        [for (final other in after) (other.id, other.enabled)],
        [for (final other in before) (other.id, other.enabled)],
      );
      // Fuera de rango no vale, y el efectivo no tiene comisión.
      await expectLater(
        settings.setMethodFee(method.id, const MethodFee(percent: 3.999)),
        throwsA(isA<SettingsFailure>()),
      );
      await expectLater(
        settings.setMethodFee(
          before.firstWhere((method) => method.cash).id,
          const MethodFee(percent: 1),
        ),
        throwsA(isA<SettingsFailure>()),
      );
    } finally {
      await settings.setMethodFee(method.id, method.fee);
    }
    expect(
      (await settings.methods())
          .firstWhere((other) => other.id == method.id)
          .fee,
      method.fee,
    );
  });

  test(
    'una administradora pone los métodos de pago en otro orden, de una vez',
    () async {
      final settings = await enter('Valeria Quispe');
      final before = [for (final method in await settings.methods()) method.id];
      expect(before.length, greaterThan(1));
      // El último pasa a ser el primero.
      final moved = [before.last, ...before.take(before.length - 1)];

      try {
        await settings.orderMethods(moved);
        final after = await settings.methods();
        expect([for (final method in after) method.id], moved);
      } finally {
        await settings.orderMethods(before);
      }
      expect([
        for (final method in await settings.methods()) method.id,
      ], before);
      // A medias no se ordena.
      await expectLater(
        settings.orderMethods([before.first]),
        throwsA(isA<SettingsFailure>()),
      );
    },
  );

  test('una administradora pone la impresora de tickets, la prueba y la deja como estaba', () async {
    final settings = await enter('Valeria Quispe');
    final before = await settings.ticketPrinter();
    const printer = TicketPrinterSetup(
      roll: PrinterRoll.mm58,
      host: '192.168.1.50',
      printOnCharge: true,
    );

    try {
      await settings.saveTicketPrinter(printer);
      expect(await settings.ticketPrinter(), printer);
      // Recepción, que es quien cobra, también la lee.
      expect(await (await enter('Rosa Mendoza')).ticketPrinter(), printer);

      // Sin dirección vale: es la de un centro que solo imprime desde un ordenador.
      const installed = TicketPrinterSetup(
        roll: PrinterRoll.mm80,
        host: null,
        printOnCharge: false,
      );
      await settings.saveTicketPrinter(installed);
      expect(await settings.ticketPrinter(), installed);

      // Una dirección con su puerto no vale, y no cambia nada.
      await expectLater(
        settings.saveTicketPrinter(
          const TicketPrinterSetup(
            roll: PrinterRoll.mm80,
            host: '192.168.1.50:9100',
            printOnCharge: false,
          ),
        ),
        throwsA(isA<SettingsFailure>()),
      );
      expect(await settings.ticketPrinter(), installed);

      // El ticket de prueba llega en PDF, para cualquiera de los dos rollos.
      for (final roll in PrinterRoll.values) {
        final sample = await settings.sampleTicket(roll);
        expect(String.fromCharCodes(sample.take(5)), '%PDF-');
      }

      await settings.saveTicketPrinter(null);
      expect(await settings.ticketPrinter(), isNull);
    } finally {
      await settings.saveTicketPrinter(before);
    }
    expect(await settings.ticketPrinter(), before);
  });

  test('recepción no cambia las reglas ni los métodos de pago', () async {
    final settings = await enter('Rosa Mendoza');
    final admin = await enter('Valeria Quispe');
    final rules = await admin.rules();
    final methods = await admin.methods();

    await expectLater(
      settings.saveRules(rules),
      throwsA(isA<SettingsFailure>()),
    );
    await expectLater(
      settings.setMethod(methods.first.id, enabled: methods.first.enabled),
      throwsA(isA<SettingsFailure>()),
    );
    await expectLater(
      settings.orderMethods([for (final method in methods) method.id]),
      throwsA(isA<SettingsFailure>()),
    );
    await expectLater(
      settings.saveTicketPrinter(await admin.ticketPrinter()),
      throwsA(isA<SettingsFailure>()),
    );
    await expectLater(
      settings.sampleTicket(PrinterRoll.mm80),
      throwsA(isA<SettingsFailure>()),
    );
  });

  test(
    'una administradora ve los dispositivos del centro y desvincula uno',
    () async {
      final gateway = DevicesApiGateway(await session('Valeria Quispe'));
      final devices = await gateway.devices();
      // Desde el que se mira es uno solo, tiene acceso y va el primero.
      expect(devices.all.where((device) => device.current), hasLength(1));
      expect(devices.linked.first.current, isTrue);
      expect(devices.linked.first.lastUsedAt, isNotNull);
      expect(
        devices.unlinked.every((device) => device.unlinkedAt != null),
        isTrue,
      );

      // Uno de prueba que tenga acceso lo pierde, y los demás siguen como estaban.
      const probe = 'Prueba del frontal';
      final probes = [
        for (final device in devices.linked)
          if (device.name == probe && !device.current) device.id,
      ];
      for (final id in probes) {
        await gateway.unlink(id);
      }
      final after = await gateway.devices();
      expect(after.linked.where((device) => device.name == probe), isEmpty);
      expect(after.linked.length, devices.linked.length - probes.length);
      expect(after.linked.first.current, isTrue);

      // Desvincular uno que ya no entraba no es un error, ni cambia cuándo dejó de entrar.
      final gone = after.unlinked.firstOrNull;
      if (gone != null) {
        await gateway.unlink(gone.id);
        final again = (await gateway.devices()).unlinked.firstWhere(
          (device) => device.id == gone.id,
        );
        expect(again.unlinkedAt, gone.unlinkedAt);
      }

      // Uno que no es del centro no existe.
      await expectLater(
        gateway.unlink('00000000-0000-7000-8000-000000000000'),
        throwsA(isA<SettingsFailure>()),
      );
    },
  );

  test(
    'una administradora pide una copia de los datos y la descarga',
    () async {
      final gateway = DataExportsApiGateway(await session('Valeria Quispe'));
      final before = await gateway.exports();

      // Pedirla no la genera: queda preparándose y la lista dice cuándo está lista.
      await gateway.requestCenterExport();
      var exports = await gateway.exports();
      for (var attempt = 0; exports.anyPreparing && attempt < 200; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        exports = await gateway.exports();
      }
      expect(exports.all.length, before.all.length + 1);
      final export = exports.all.first;
      expect(export.status, DataExportStatus.ready);
      expect(export.wholeCenter, isTrue);
      expect(export.requestedBy, 'Valeria Quispe');
      expect(export.sizeBytes, greaterThan(0));
      // Se puede guardar durante una semana.
      expect(
        export.availableUntil!.difference(DateTime.now()).inHours,
        inInclusiveRange(7 * 24 - 1, 7 * 24),
      );

      // Se descarga a un fichero, entera, y de ella no queda nada al acabar.
      final progress = <double?>[];
      final path = await gateway.fetch(export, onProgress: progress.add);
      final file = File(path);
      expect(path, endsWith(export.fileName));
      expect(await file.length(), export.sizeBytes);
      // Un ZIP empieza por «PK».
      expect((await file.openRead(0, 2).first), [0x50, 0x4B]);
      expect(progress.last, 1);
      await gateway.discard(path);
      expect(await file.exists(), isFalse);
      expect(await file.parent.exists(), isFalse);
    },
  );

  test('recepción no ve ni pide copias de los datos', () async {
    final gateway = DataExportsApiGateway(await session('Rosa Mendoza'));
    await expectLater(gateway.exports(), throwsA(isA<SettingsFailure>()));
    await expectLater(
      gateway.requestCenterExport(),
      throwsA(isA<SettingsFailure>()),
    );
  });

  test(
    'una administradora lleva la puesta en marcha y parte del catálogo base',
    () async {
      final client = await session('Valeria Quispe');
      final setup = SetupApiGateway(client);
      final catalog = CatalogApiGateway(client);
      final before = await setup.progress();
      expect([for (final state in before.steps) state.step], SetupStep.values);
      // El centro de ejemplo da citas, aunque no tenga puestos su razón social ni su RUC.
      expect(before.readyToBook, isTrue);
      expect(before.missingToBook, isEmpty);
      expect(
        {
          for (final state in before.steps)
            if (state.minimum) state.step,
        },
        {
          SetupStep.openingHours,
          SetupStep.resources,
          SetupStep.catalog,
          SetupStep.team,
        },
      );
      expect(
        {
          for (final state in before.steps)
            if (state.manual) state.step,
        },
        {SetupStep.cash},
      );
      expect(
        {
          for (final state in before.steps)
            if (state.skippable) state.step,
        },
        {SetupStep.documents},
      );

      SetupStatus statusOf(SetupProgress progress, SetupStep step) =>
          progress.steps.firstWhere((state) => state.step == step).status;
      final invalid = throwsA(
        isA<SettingsFailure>().having(
          (failure) => failure.reason,
          'reason',
          SettingsFailureReason.invalid,
        ),
      );

      // Lo que no deja rastro se marca y se desmarca, y el porcentaje lo nota.
      final cash = statusOf(before, SetupStep.cash);
      final flipped = cash == SetupStatus.done
          ? SetupStatus.pending
          : SetupStatus.done;
      try {
        await setup.mark(SetupStep.cash, flipped);
        final marked = await setup.progress();
        expect(statusOf(marked, SetupStep.cash), flipped);
        expect(marked.percent, isNot(before.percent));
        // Lo que se comprueba solo no se marca, y lo que no es opcional no se descarta.
        await expectLater(
          setup.mark(SetupStep.team, SetupStatus.done),
          invalid,
        );
        await expectLater(
          setup.mark(SetupStep.cash, SetupStatus.skipped),
          invalid,
        );
      } finally {
        await setup.mark(SetupStep.cash, cash);
      }
      final after = await setup.progress();
      expect(after.percent, before.percent);
      expect(statusOf(after, SetupStep.cash), cash);

      // El catálogo base lo publica la plataforma (el cargador de datos de ejemplo deja uno).
      final base = await setup.baseCatalog();
      expect(base, isNotEmpty);
      final offered = base.last;
      final had = (await catalog.catalog()).services
          .where((service) => service.name == offered.name)
          .firstOrNull;
      final professional = (await catalog.catalog()).professionals.first.id;
      final created = await setup.adopt(
        BaseCatalogChoice(
          prices: {offered.id: 55.5},
          professionalIds: {professional},
        ),
      );
      if (had != null) {
        // Lo que el centro ya tiene con ese nombre no se repite.
        expect(created, 0);
      } else {
        // Nace con su precio, su duración y quien lo hace: se puede reservar tal cual.
        expect(created, 1);
        final adopted = (await catalog.catalog()).services.firstWhere(
          (service) => service.name == offered.name,
        );
        expect(adopted.price, 55.5);
        expect(adopted.durationMinutes, offered.durationMinutes);
        final sheet = await catalog.service(adopted.id);
        expect(sheet.basics.professionalIds, {professional});
        // Deja de ofrecerse: el catálogo del centro queda como estaba.
        await catalog.saveService(
          adopted.id,
          sheet.basics.withActive(active: false),
        );
      }
      // Un servicio que no es del catálogo base no se adopta.
      await expectLater(
        setup.adopt(
          const BaseCatalogChoice(
            prices: {'00000000-0000-7000-8000-000000000000': 10},
            professionalIds: {},
          ),
        ),
        invalid,
      );
    },
  );

  test('recepción no lleva la puesta en marcha', () async {
    final setup = SetupApiGateway(await session('Rosa Mendoza'));
    await expectLater(setup.progress(), throwsA(isA<SettingsFailure>()));
    await expectLater(setup.baseCatalog(), throwsA(isA<SettingsFailure>()));
  });

  test('recepción no ve los dispositivos del centro', () async {
    final gateway = DevicesApiGateway(await session('Rosa Mendoza'));
    await expectLater(gateway.devices(), throwsA(isA<SettingsFailure>()));
  });

  test(
    'recepción lee los textos de los mensajes, pero no los cambia',
    () async {
      final messages = MessagesApiGateway(await session('Rosa Mendoza'));
      final reminder = (await messages.messages()).firstWhere(
        (message) => message.channel == MessageChannel.whatsapp,
      );

      await expectLater(
        messages.save(reminder.kind, reminder.channel, reminder.text),
        throwsA(isA<SettingsFailure>()),
      );
      await expectLater(
        messages.reset(reminder.kind, reminder.channel),
        throwsA(isA<SettingsFailure>()),
      );
    },
  );

  test(
    'las fichas se importan desde un archivo: plantilla, vista previa y alta',
    () async {
      final api = await session('Valeria Quispe');
      final imports = ClientImportApiGateway(api);
      final clients = ClientsApiGateway(api, BranchDirectory(api));
      Matcher fails(SettingsFailureReason reason) => throwsA(
        isA<SettingsFailure>().having((f) => f.reason, 'reason', reason),
      );

      // La plantilla es un Excel de verdad, y no se queda en el dispositivo.
      final template = await imports.fetchTemplate();
      expect((await File(template).readAsBytes()).sublist(0, 2), [0x50, 0x4B]);
      await imports.discard(template);
      expect(File(template).existsSync(), isFalse);

      // Una ficha con un teléfono propio de la prueba. Si una pasada anterior no terminó,
      // se quita la que dejó.
      const phone = '+51900000095';
      for (final left in await clients.duplicates(phone)) {
        await clients.suppress(left.id);
      }

      Uint8List csv(String text) => Uint8List.fromList(utf8.encode(text));
      final file = csv(
        'Nombre,Teléfono,Notas\n'
        'Prueba de Importación,900000095,La usan las pruebas de la app.\n'
        'Sin Teléfono,,\n'
        'Prueba Repetida,900 000 095,\n',
      );
      final preview = await imports.upload(
        fileName: 'prueba.csv',
        content: file,
      );
      expect(preview.rows.map((row) => row.status), [
        ImportRowStatus.valid,
        ImportRowStatus.invalid,
        ImportRowStatus.duplicate,
      ]);
      // El teléfono queda con el prefijo del país del centro.
      expect(preview.rows.first.phone, phone);
      expect(preview.rows[1].problems, ['Falta el teléfono']);
      expect(preview.rows[2].duplicateOfRow, 2);
      // La vista previa no crea nada.
      expect(await clients.duplicates(phone), isEmpty);

      expect(await imports.confirm(preview.id, includeDuplicates: false), 1);
      final created = (await clients.duplicates(phone)).single;
      expect(created.fullName, 'Prueba de Importación');

      // Subido otra vez, la que ya está no se repite.
      final again = await imports.upload(fileName: 'prueba.csv', content: file);
      expect(again.rows.first.status, ImportRowStatus.duplicate);
      expect(again.rows.first.duplicateOfName, 'Prueba de Importación');

      // A cada archivo que no vale se le dice lo suyo.
      await expectLater(
        imports.upload(
          fileName: 'sin-telefono.csv',
          content: csv('Nombre,Email\nLuz,luz@prueba.test\n'),
        ),
        fails(SettingsFailureReason.importColumnsMissing),
      );
      await expectLater(
        imports.upload(fileName: 'nada.xlsx', content: csv('no es un Excel')),
        fails(SettingsFailureReason.importFileInvalid),
      );

      // Importar es cosa de administración.
      final reception = ClientImportApiGateway(await session('Rosa Mendoza'));
      await expectLater(
        reception.fetchTemplate(),
        throwsA(isA<SettingsFailure>()),
      );

      // La ficha de la prueba no se queda en el centro.
      await clients.suppress(created.id);
      expect(await clients.duplicates(phone), isEmpty);
    },
  );

  test('los informes y el registro de accesos, de principio a fin', () async {
    final api = await session('Valeria Quispe');
    final reports = ReportsApiGateway(api, BranchDirectory(api));
    final today = await reports.today();
    final month = ReportPeriod.of(ReportSpan.month, today, today: today);

    // Cada bloque trae sus cifras, comparadas con los mismos días del mes anterior, las
    // principales señaladas, y sus tablas con una celda por columna.
    for (final block in ReportBlock.values) {
      final report = await reports.report((
        block: block,
        span: month.span,
        from: month.from,
        to: month.to,
      ));
      expect(report.headlines, isNotEmpty, reason: '$block');
      expect(
        report.previousFrom,
        DateTime(today.year, today.month - 1),
        reason: '$block',
      );
      expect(report.currency, 'PEN', reason: '$block');
      expect(report.metrics, isNotEmpty, reason: '$block');
      expect(report.previousTo.isBefore(month.from), isTrue, reason: '$block');
      for (final table in report.tables) {
        expect(table.columns, isNotEmpty, reason: '$block · ${table.title}');
        for (final row in table.rows) {
          expect(
            row.length,
            table.columns.length,
            reason: '$block · ${table.title}',
          );
        }
      }
    }

    // El mismo informe, en un Excel de verdad que no se queda en el dispositivo.
    final path = await reports.fetchExport((
      block: ReportBlock.sales,
      span: month.span,
      from: month.from,
      to: month.to,
    ));
    expect((await File(path).readAsBytes()).sublist(0, 2), [0x50, 0x4B]);
    await reports.discard(path);
    expect(File(path).existsSync(), isFalse);

    // El registro de accesos, del más reciente al más antiguo.
    final accesses = await reports.clinicalAccesses(page: 0);
    for (var index = 1; index < accesses.accesses.length; index++) {
      expect(
        accesses.accesses[index].at.isAfter(accesses.accesses[index - 1].at),
        isFalse,
      );
    }

    // El registro de actividad: algo hay, lo más reciente primero, y cada línea dice qué
    // se hizo y quién.
    final activity = await reports.activity(page: 0);
    expect(activity.entries, isNotEmpty);
    // Acotado en el tiempo: desde mañana no hay nada, y desde hace un rato, solo lo de
    // después de ese momento.
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    expect((await reports.activity(page: 0, since: tomorrow)).entries, isEmpty);
    final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
    final recent = await reports.activity(page: 0, since: hourAgo);
    expect(
      recent.entries.every((entry) => !entry.at.isBefore(hourAgo)),
      isTrue,
    );
    for (var index = 1; index < activity.entries.length; index++) {
      expect(
        activity.entries[index].at.isAfter(activity.entries[index - 1].at),
        isFalse,
      );
    }
    for (final entry in activity.entries) {
      expect(entry.action, isNotEmpty);
      if (entry.actor == ActivityActor.employee) {
        expect(entry.actorName, isNotEmpty);
      }
    }

    // Nada de esto es de recepción.
    final reception = ReportsApiGateway(
      await session('Rosa Mendoza'),
      BranchDirectory(api),
    );
    await expectLater(
      reception.report((
        block: ReportBlock.sales,
        span: month.span,
        from: month.from,
        to: month.to,
      )),
      throwsA(isA<SettingsFailure>()),
    );
    await expectLater(
      reception.clinicalAccesses(page: 0),
      throwsA(isA<SettingsFailure>()),
    );
    await expectLater(
      reception.activity(page: 0),
      throwsA(isA<SettingsFailure>()),
    );
  });
}
