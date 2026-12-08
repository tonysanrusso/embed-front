import 'dart:convert';
import 'dart:io';

import 'package:embed_staff/core/api/api_client.dart';
import 'package:embed_staff/core/api/branch_directory.dart';
import 'package:embed_staff/features/access/data/access_api_gateway.dart';
import 'package:embed_staff/features/agenda/data/agenda_api_gateway.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_action.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_outcome.dart';
import 'package:embed_staff/features/booking/data/booking_api_gateway.dart';
import 'package:embed_staff/features/booking/domain/model/appointment_to_move.dart';
import 'package:embed_staff/features/booking/domain/model/booking_failure.dart';
import 'package:embed_staff/features/booking/domain/model/booking_line.dart';
import 'package:embed_staff/features/booking/domain/model/waitlist_entry.dart';
import 'package:embed_staff/features/booking/domain/model/booking_offer.dart';
import 'package:embed_staff/features/booking/domain/model/booking_series.dart';
import 'package:embed_staff/features/booking/domain/model/move_line.dart';
import 'package:flutter_test/flutter_test.dart';

/// «Nueva cita» y el detalle de la cita contra el back real del entorno local, entrando
/// como recepción.
///
/// No forma parte de `flutter test`: necesita el back en el 8081 y los datos de ejemplo de
/// embed-back cargados. Se lanza a propósito:
///
///     flutter test integration/booking_live_test.dart
///
/// Reserva una cita de verdad, la confirma y la cancela, todo con las operaciones de la
/// app: queda en el historial como cancelada a tiempo y su hueco vuelve a estar libre.
void main() {
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final baseUrl = sample['api'] as String;
  final deviceToken =
      (sample['device'] as Map<String, dynamic>)['token'] as String;
  final pin =
      (sample['pins'] as Map<String, dynamic>)['Rosa Mendoza'] as String;

  test('recepción busca a una clienta, ve las horas libres y reserva', () async {
    final client = ApiClient(baseUrl: baseUrl);
    addTearDown(client.close);
    final access = AccessApiGateway(client);
    final rosa = (await access.pinRoster(deviceToken: deviceToken)).employees
        .firstWhere((employee) => employee.fullName == 'Rosa Mendoza');
    await access.loginWithPin(
      deviceToken: deviceToken,
      employeeId: rosa.id,
      pin: pin,
    );
    final branches = BranchDirectory(client);
    final booking = BookingApiGateway(client, branches);
    final agenda = AgendaApiGateway(client, branches);
    final today = (await agenda.now()).day;
    const note = 'Prueba automática del frontal';

    // La clienta, y el aviso de que su teléfono ya existe.
    final found = await booking.searchClients('ar');
    expect(found, isNotEmpty, reason: 'no hay clientas con «ar» en su nombre');
    final who = found.first;
    expect(
      (await booking.findDuplicates(who.phone)).map((client) => client.id),
      contains(who.id),
    );

    // Un servicio sin variantes y quien lo hace.
    final catalog = await booking.loadCatalog();
    expect(catalog.services, isNotEmpty);
    BookingLine? line;
    for (final service in catalog.services.where((s) => !s.hasVariants)) {
      final choices = await booking.serviceChoices(service.id);
      final enabled = catalog.professionals.where(
        (professional) => choices.professionalIds.contains(professional.id),
      );
      if (enabled.isNotEmpty) {
        line = BookingLine(service: service, professional: enabled.first);
        break;
      }
    }
    expect(line, isNotNull, reason: 'ningún servicio tiene profesional');
    final lines = [line!];

    // El primer día con al menos dos huecos, a partir de dentro de tres: cancelar después
    // con tanta antelación no cuenta como falta para la clienta, y hace falta un segundo
    // hueco para mover la cita. Las pruebas que cobran citas van llenando esos días.
    BookingOffer? offer;
    late DateTime day;
    for (var ahead = 3; ahead < 17 && offer == null; ahead++) {
      day = DateTime.utc(today.year, today.month, today.day + ahead);
      final candidate = await booking.findSlots(
        day: day,
        clientId: who.id,
        lines: lines,
        fromNow: false,
      );
      if (candidate.slots.length > 1) {
        offer = candidate;
      }
    }
    expect(offer, isNotNull, reason: 'no hay dos huecos en los próximos días');
    expect(offer!.currency, 'PEN');
    expect(offer.total, greaterThan(0));
    expect(offer.quotes.single.durationMinutes, greaterThan(0));
    final slot = offer.slots.last;
    expect(slot.lines.single.startsAt.isUtc, isTrue);
    expect(slot.startMinute, inInclusiveRange(0, 24 * 60 - 1));
    expect(slot.endMinute, greaterThan(slot.startMinute));

    await booking.book(clientId: who.id, lines: lines, slot: slot, notes: note);
    // La cita de la prueba se reconoce en la agenda por su nota.
    Future<AgendaAppointment?> booked() async =>
        (await agenda.loadDay(day)).appointments
            .where((appointment) => appointment.notes == note)
            .firstOrNull;
    // Pase lo que pase después, no se queda ocupando el hueco.
    addTearDown(() async {
      final left = await booked();
      if (left != null && left.canCancelAhead) {
        await agenda.act(
          left.id,
          VisitAction.cancelByCenter,
          reason: 'Fin de la prueba',
        );
      }
    });

    // Esa hora ya no se ofrece, y quien la tuviera elegida recibe el aviso.
    final after = await booking.findSlots(
      day: day,
      clientId: who.id,
      lines: lines,
      fromNow: false,
    );
    expect(
      after.slots.map((free) => free.startMinute),
      isNot(contains(slot.startMinute)),
    );
    await expectLater(
      booking.book(clientId: who.id, lines: lines, slot: slot),
      throwsA(
        isA<BookingFailure>().having(
          (failure) => failure.reason,
          'reason',
          BookingFailureReason.slotGone,
        ),
      ),
    );

    // En la agenda de ese día la cita está entera, con sus nombres y su importe.
    final appointment = (await booked())!;
    expect(appointment.clientName, who.fullName);
    expect(appointment.span.start, slot.startMinute);
    expect(appointment.total, offer.total);
    expect(appointment.services.single.serviceName, lines.single.service.name);
    expect(
      appointment.services.single.professionalName,
      lines.single.professional.fullName,
    );

    // Recepción la lleva por sus estados. Si pide adelanto, espera a que se cobre y
    // no se puede confirmar todavía.
    expect(appointment.awaitsDeposit, offer.asksDeposit);
    if (appointment.canConfirm) {
      await agenda.act(appointment.id, VisitAction.confirm);
      expect((await booked())!.visit, VisitStatus.confirmed);
    }

    // Se mueve a otra hora del mismo día. Su propia hora sale como libre; al moverla
    // conserva su nota y su precio, y el hueco que deja vuelve a ofrecerse.
    final service = appointment.services.single;
    final toMove = AppointmentToMove(
      appointmentId: appointment.id,
      clientName: appointment.clientName,
      day: day,
      startMinute: appointment.span.start,
      endMinute: appointment.span.end,
      notes: appointment.notes,
      lines: [
        MoveLine(
          lineId: service.lineId,
          serviceId: service.serviceId,
          variantId: service.variantId,
          serviceName: service.serviceName,
          professionalId: service.professionalId,
          professionalName: service.professionalName,
        ),
      ],
    );
    final moves = await booking.findMoveSlots(
      day: day,
      appointment: toMove,
      lines: toMove.lines,
    );
    expect(
      moves.slots.map((free) => free.startMinute),
      contains(appointment.span.start),
    );
    // Mejor una hora que no pise la que deja: si la pisa, la clienta sigue ocupada en
    // parte de su hueco y este no puede volver a ofrecérsele.
    final length = appointment.span.end - appointment.span.start;
    bool clearOfOld(int startMinute) =>
        startMinute >= appointment.span.end ||
        startMinute + length <= appointment.span.start;
    final others = moves.slots.where(
      (free) => !toMove.isAt(day, free.startMinute),
    );
    final target =
        others.where((free) => clearOfOld(free.startMinute)).firstOrNull ??
        others.first;
    await booking.move(appointment: toMove, lines: toMove.lines, slot: target);
    final moved = (await booked())!;
    expect(moved.id, appointment.id);
    expect(moved.span.start, target.startMinute);
    expect(moved.total, appointment.total);
    expect(moved.services.single.lineId, service.lineId);
    // Y hay con qué avisarla: el enlace que abre WhatsApp con el mensaje ya escrito.
    final notice = await booking.rescheduleNotice(moved.id);
    expect(notice.host, 'wa.me');
    expect(notice.queryParameters['text'], isNotEmpty);

    // Cambiarla sin moverla: se le añade otra vez el mismo servicio. El que ya tenía
    // sigue siendo el mismo de la cita y conserva su precio; después se le quita y
    // queda como estaba. Solo si la cita, más larga, sigue cabiendo en su hora.
    AppointmentToMove asItIs(AgendaAppointment now) => AppointmentToMove(
      appointmentId: now.id,
      clientName: now.clientName,
      day: day,
      startMinute: now.span.start,
      endMinute: now.span.end,
      notes: now.notes,
      lines: [
        for (final each in now.services)
          MoveLine(
            lineId: each.lineId,
            serviceId: each.serviceId,
            variantId: each.variantId,
            serviceName: each.serviceName,
            professionalId: each.professionalId,
            professionalName: each.professionalName,
          ),
      ],
    );
    final single = asItIs(moved);
    final twice = [
      ...single.lines,
      MoveLine(
        serviceId: service.serviceId,
        variantId: service.variantId,
        serviceName: service.serviceName,
        professionalId: service.professionalId,
        professionalName: service.professionalName,
      ),
    ];
    final wider = await booking.findMoveSlots(
      day: day,
      appointment: single,
      lines: twice,
    );
    final sameHour = wider.slotAt(moved.span.start);
    if (sameHour != null) {
      expect(wider.quotes, hasLength(2));
      expect(wider.quotes.first.price, appointment.total);
      expect(wider.total, wider.quotes.first.price + wider.quotes.last.price);
      await booking.move(appointment: single, lines: twice, slot: sameHour);
      final changed = (await booked())!;
      expect(changed.span.start, moved.span.start);
      expect(changed.services, hasLength(2));
      expect(changed.services.first.lineId, service.lineId);
      expect(changed.total, wider.total);

      final double_ = asItIs(changed);
      final back = await booking.findMoveSlots(
        day: day,
        appointment: double_,
        lines: single.lines,
      );
      await booking.move(
        appointment: double_,
        lines: single.lines,
        slot: back.slotAt(moved.span.start)!,
      );
      final restored = (await booked())!;
      expect(restored.services.single.lineId, service.lineId);
      expect(restored.total, appointment.total);
    }
    // Con los datos de prueba muy cargados puede no quedar más que una hora pegada a
    // la anterior; entonces el hueco no queda libre entero y no hay nada que comprobar.
    if (clearOfOld(target.startMinute)) {
      expect(
        (await booking.findSlots(
          day: day,
          clientId: who.id,
          lines: lines,
          fromNow: false,
        )).slots.map((free) => free.startMinute),
        contains(slot.startMinute),
      );
    }

    // La lista de espera: se la apunta para ese servicio con esa profesional, sale con
    // sus nombres, y deja de esperar cuando se la quita.
    Future<WaitlistEntry?> waiting() async => (await booking.waitlist())
        .where((entry) => entry.client.id == who.id && entry.notes == note)
        .firstOrNull;
    for (final stale in (await booking.waitlist()).where(
      (entry) => entry.notes == note,
    )) {
      await booking.stopWaiting(stale.id);
    }
    final until = DateTime.utc(day.year, day.month, day.day + 7);
    await booking.addToWaitlist(
      clientId: who.id,
      line: lines.single,
      from: day,
      to: until,
      notes: note,
    );
    final entry = await waiting();
    expect(entry, isNotNull);
    // Encaja en un hueco de ese servicio con esa profesional en un día que le vale; no
    // en el de otra profesional, ni en un día que no le vale.
    final wanted = {lines.single.service.id: lines.single.professional.id};
    expect(
      await booking.waitlistFitting(day: day, professionalByService: wanted),
      contains(entry!.id),
    );
    expect(
      await booking.waitlistFitting(
        day: day,
        professionalByService: {
          lines.single.service.id: '00000000-0000-7000-8000-000000000000',
        },
      ),
      isNot(contains(entry.id)),
    );
    expect(
      await booking.waitlistFitting(
        day: DateTime.utc(day.year, day.month, day.day + 30),
        professionalByService: wanted,
      ),
      isNot(contains(entry.id)),
    );
    expect(entry.client.fullName, who.fullName);
    expect(entry.client.phone, who.phone);
    expect(entry.serviceName, lines.single.service.name);
    expect(entry.professionalName, lines.single.professional.fullName);
    expect(Branch.dateText(entry.from), Branch.dateText(day));
    expect(Branch.dateText(entry.to), Branch.dateText(until));
    await booking.stopWaiting(entry.id);
    expect(await waiting(), isNull);
    // Y sale también cuando se le reserva: queda enlazada con su cita.
    await booking.addToWaitlist(
      clientId: who.id,
      line: lines.single,
      from: day,
      to: day,
      notes: note,
    );
    await booking.markWaitlistBooked((await waiting())!.id, appointment.id);
    expect(await waiting(), isNull);

    // Cancelada con tres días o más de antelación no cuenta como falta, y deja la
    // agenda. Cancelarla otra vez ya no vale: está como la dejó la primera.
    expect(
      await agenda.act(
        appointment.id,
        VisitAction.cancelByClient,
        reason: 'Fin de la prueba',
      ),
      VisitOutcome.cancelledOnTime,
    );
    expect(await booked(), isNull);
    await expectLater(
      agenda.act(appointment.id, VisitAction.cancelByClient),
      throwsA(
        isA<AgendaFailure>().having(
          (failure) => failure.reason,
          'reason',
          AgendaFailureReason.outdated,
        ),
      ),
    );
  });

  test('una atención sin cita nace llegada, y una cita que se repite reserva cada una', () async {
    final client = ApiClient(baseUrl: baseUrl);
    addTearDown(client.close);
    final access = AccessApiGateway(client);
    final rosa = (await access.pinRoster(deviceToken: deviceToken)).employees
        .firstWhere((employee) => employee.fullName == 'Rosa Mendoza');
    await access.loginWithPin(
      deviceToken: deviceToken,
      employeeId: rosa.id,
      pin: pin,
    );
    final branches = BranchDirectory(client);
    final booking = BookingApiGateway(client, branches);
    final agenda = AgendaApiGateway(client, branches);
    const note = 'Prueba automática del frontal: sin cita y serie';
    final moment = await agenda.now();
    final today = moment.day;

    // Un servicio que no pide ficha, sin variantes, y quien lo hace.
    final catalog = await booking.loadCatalog();
    BookingLine? line;
    for (final service in catalog.services.where(
      (service) => !service.hasVariants && service.walkInAllowed,
    )) {
      final choices = await booking.serviceChoices(service.id);
      final enabled = catalog.professionals.where(
        (professional) => choices.professionalIds.contains(professional.id),
      );
      if (enabled.isNotEmpty) {
        line = BookingLine(service: service, professional: enabled.first);
        break;
      }
    }
    expect(line, isNotNull, reason: 'ningún servicio admite a alguien de paso');
    final lines = [line!];

    // Hoy, «desde ahora» añade como mucho este mismo minuto a las horas de la rejilla, y
    // no propone ninguna que empiece más tarde que la espera máxima.
    final grid = await booking.findSlots(
      day: today,
      clientId: null,
      lines: lines,
      fromNow: false,
    );
    final fromNow = await booking.findSlots(
      day: today,
      clientId: null,
      lines: lines,
      fromNow: true,
    );
    expect(grid.startsNow, isFalse);
    final gridMinutes = grid.slots.map((slot) => slot.startMinute).toSet();
    expect(
      fromNow.slots.where((slot) => !gridMinutes.contains(slot.startMinute)),
      hasLength(fromNow.startsNow ? inInclusiveRange(0, 1) : 0),
    );
    expect(
      fromNow.slots.every(
        (slot) =>
            slot.startMinute <=
            moment.minuteOfDay + fromNow.walkInMaxWaitMinutes,
      ),
      isTrue,
    );

    // Un día con dos huecos, a tres o más de hoy, y con el mismo día de la semana
    // siguiente por delante.
    BookingOffer? offer;
    late DateTime day;
    for (var ahead = 3; ahead < 17 && offer == null; ahead++) {
      day = DateTime.utc(today.year, today.month, today.day + ahead);
      final candidate = await booking.findSlots(
        day: day,
        clientId: null,
        lines: lines,
        fromNow: false,
      );
      if (candidate.slots.length >= 2) {
        offer = candidate;
      }
    }
    expect(offer, isNotNull, reason: 'no hay dos huecos en los próximos días');
    final nextWeek = day.add(const Duration(days: 7));

    Future<List<AgendaAppointment>> mine(DateTime when) async => [
      for (final appointment in (await agenda.loadDay(when)).appointments)
        if (appointment.notes == note) appointment,
    ];
    // Pase lo que pase, nada de esto se queda ocupando la agenda: lo reservado se
    // cancela, y lo que ya está llegado se deja como no realizado.
    addTearDown(() async {
      for (final when in [today, day, nextWeek]) {
        for (final left in await mine(when)) {
          if (left.canCancelAhead) {
            await agenda.act(left.id, VisitAction.cancelByCenter, reason: note);
          } else {
            for (final service in left.services.where(
              (service) => service.status == LineStatus.pending,
            )) {
              await agenda.dropService(left.id, service.lineId, note);
            }
          }
        }
      }
    });

    // Una atención sin cita empieza ahora: a días vista no se registra.
    await expectLater(
      booking.attendNow(
        clientId: null,
        lines: lines,
        slot: offer!.slots.last,
        notes: note,
      ),
      throwsA(
        isA<BookingFailure>().having(
          (failure) => failure.reason,
          'reason',
          BookingFailureReason.walkInNoLongerNow,
        ),
      ),
    );
    // Si ahora cabe (depende de la hora a la que se pase la prueba), alguien de paso queda
    // en la agenda sin nombre y ya llegado.
    if (fromNow.slots.isNotEmpty) {
      await booking.attendNow(
        clientId: null,
        lines: lines,
        slot: fromNow.slots.first,
        notes: note,
      );
      // Una ya llegada no se cancela: la de cada pasada queda cerrada como no realizada,
      // así que la de ahora es la única que sigue llegada.
      final attended = (await mine(
        today,
      )).singleWhere((appointment) => appointment.visit == VisitStatus.arrived);
      expect(attended.clientId, isNull);
      expect(attended.span.start, fromNow.slots.first.startMinute);
    }

    // Una cita que se repite a la semana siguiente, para alguien con ficha.
    final who = (await booking.searchClients('ar')).first;
    final series = await booking.bookSeries(
      clientId: who.id,
      lines: lines,
      slot: offer.slots.first,
      repeat: const Repeat(everyWeeks: 1, occurrences: 2),
      notes: note,
    );
    expect(series.occurrences.map((occurrence) => occurrence.day), [
      day,
      nextWeek,
    ]);
    expect(
      series.occurrences.every(
        (occurrence) =>
            occurrence.startMinute == offer!.slots.first.startMinute,
      ),
      isTrue,
    );
    // La primera cabía seguro; la segunda se ha reservado o se dice por qué no.
    expect(series.occurrences.first.notBooked, isNull);
    final first = (await mine(day))
        .firstWhere((appointment) => appointment.clientId == who.id);
    expect(first.id, series.firstAppointmentId);
    final second = (await mine(nextWeek))
        .where((appointment) => appointment.clientId == who.id);
    expect(second.length, series.occurrences.last.notBooked == null ? 1 : 0);
  });
}
