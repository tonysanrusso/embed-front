import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../../../core/api/tag_color.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/branch_directory.dart';
import '../domain/model/appointment_to_move.dart';
import '../domain/model/move_line.dart';
import '../domain/model/booking_catalog.dart';
import '../domain/model/booking_failure.dart';
import '../domain/model/booking_line.dart';
import '../domain/model/closed_day.dart';
import '../domain/model/booking_offer.dart';
import '../domain/model/client_booking.dart';
import '../domain/model/booking_professional.dart';
import '../domain/model/booking_series.dart';
import '../domain/model/booking_slot.dart';
import '../domain/model/client_summary.dart';
import '../domain/model/line_quote.dart';
import '../domain/model/service_choices.dart';
import '../domain/model/service_option.dart';
import '../domain/model/slot_line.dart';
import '../domain/model/variant_option.dart';
import '../domain/model/waitlist_entry.dart';
import '../domain/port/booking_gateway.dart';

/// La reserva de una cita contra la API de la app.
class BookingApiGateway implements BookingGateway {
  const BookingApiGateway(this._client, this._branches);

  // Cuántas clientas se enseñan al buscar: las que caben a la vista sin desplazar.
  static const _searchSize = 6;

  // Códigos de error del back (tabla de app-api.yaml) que la reserva distingue.
  static const _reasons = {
    'ERR-APT-409': BookingFailureReason.slotGone,
    'ERR-APT-4222': BookingFailureReason.slotGone,
    'ERR-APT-4225': BookingFailureReason.slotGone,
    'ERR-APT-4226': BookingFailureReason.slotGone,
    'ERR-APT-4221': BookingFailureReason.outdated,
    'ERR-APT-404': BookingFailureReason.notMovable,
    'ERR-APT-4223': BookingFailureReason.notMovable,
    'ERR-APT-4235': BookingFailureReason.walkInNoLongerNow,
    'ERR-CTR-4031': BookingFailureReason.centerSuspended,
  };

  final ApiClient _client;
  final BranchDirectory _branches;

  @override
  Future<List<ClientSummary>> searchClients(String text) => _guarded(() async {
    final page = await _client.send(
      (api) =>
          api.getAppClientsApi().searchClients(search: text, size: _searchSize),
    );
    return page.content.map(_summary).toList();
  });

  @override
  Future<List<ClientSummary>> findDuplicates(String phone) =>
      _guarded(() async {
        final found = await _client.send(
          (api) => api.getAppClientsApi().findClientDuplicates(phone: phone),
        );
        return found.map(_summary).toList();
      });

  @override
  Future<ClientSummary> registerClient({
    required String fullName,
    required String phone,
  }) => _guarded(() async {
    final created = await _client.send(
      (api) => api.getAppClientsApi().registerClient(
        clientRequest: dto.ClientRequest(fullName: fullName, phone: phone),
      ),
    );
    return ClientSummary(
      id: created.id,
      fullName: fullName,
      phone: phone,
      fullRegistration: false,
    );
  });

  @override
  Future<BookingCatalog> loadCatalog() => _guarded(() async {
    final results = await Future.wait<Object>([
      _client.send((api) => api.getAppCatalogApi().listServices(active: true)),
      _client.send((api) => api.getAppEmployeesApi().listProfessionals()),
    ], eagerError: true);
    return BookingCatalog(
      services: [
        for (final service in results[0] as List<dto.ServiceSummaryResponse>)
          ServiceOption(
            id: service.id,
            name: service.name,
            basePrice: service.basePrice.toDouble(),
            currency: service.currency,
            durationMinutes: service.durationMinutes,
            hasVariants: service.hasVariants,
            walkInAllowed: service.walkInAllowed,
          ),
      ],
      professionals: [
        for (final professional in results[1] as List<dto.ProfessionalResponse>)
          BookingProfessional(
            id: professional.id,
            fullName: professional.fullName,
          ),
      ],
    );
  });

  @override
  Future<ServiceChoices> serviceChoices(String serviceId) => _guarded(() async {
    final service = await _client.send(
      (api) => api.getAppCatalogApi().getService(id: serviceId),
    );
    return ServiceChoices(
      professionalIds: service.professionalIds.toSet(),
      variants: [
        for (final variant in service.variants)
          if (variant.id != null && (variant.active ?? true))
            VariantOption(id: variant.id!, name: variant.name),
      ],
    );
  });

  @override
  Future<BookingOffer> findSlots({
    required DateTime day,
    required String? clientId,
    required List<BookingLine> lines,
    required bool fromNow,
  }) => _offer(
    dto.AvailabilityRequest(
      date: Branch.dateText(day),
      clientId: clientId,
      fromNow: fromNow,
      lines: [
        for (final line in lines)
          dto.AvailabilityLineRequest(
            serviceId: line.service.id,
            variantId: line.variant?.id,
            professionalId: line.professional.id,
          ),
      ],
    ),
  );

  @override
  Future<BookingOffer> findMoveSlots({
    required DateTime day,
    required AppointmentToMove appointment,
    required List<MoveLine> lines,
  }) => _offer(
    dto.AvailabilityRequest(
      date: Branch.dateText(day),
      appointmentId: appointment.appointmentId,
      lines: [
        for (final line in lines)
          dto.AvailabilityLineRequest(
            serviceId: line.serviceId,
            variantId: line.variantId,
            professionalId: line.professionalId,
          ),
      ],
    ),
  );

  @override
  Future<void> move({
    required AppointmentToMove appointment,
    required List<MoveLine> lines,
    required BookingSlot slot,
  }) => _guarded(() async {
    await _client.send(
      (api) => api.getAppAppointmentsApi().rescheduleAppointment(
        id: appointment.appointmentId,
        appointmentRequest: dto.AppointmentRequest(
          notes: appointment.notes,
          lines: [
            // Con su identificador, un servicio de la cita sigue siendo el mismo, y
            // conserva lo que se fijó al reservar si no cambia; sin él, es uno nuevo.
            for (final (index, line) in lines.indexed)
              dto.AppointmentLineRequest(
                id: line.lineId,
                serviceId: line.serviceId,
                variantId: line.variantId,
                professionalId: line.professionalId,
                roomId: slot.lines[index].roomId,
                startsAt: slot.lines[index].startsAt,
              ),
          ],
        ),
      ),
    );
  });

  /// Lo que costaría una cita y sus horas libres de un día, en la hora de la sede.
  Future<BookingOffer> _offer(dto.AvailabilityRequest request) =>
      _guarded(() async {
        final branch = await _branches.main();
        final found = await _client.send(
          (api) => api.getAppAgendaApi().findAppointmentSlots(
            availabilityRequest: request,
          ),
        );
        // Sin ninguna hora, se mira si es que el centro no abre: se dirá eso, y no que la
        // cita no cabe.
        final closed = found.slots.isEmpty
            ? await _closed(branch.id, request.date)
            : null;
        return BookingOffer(
          closed: closed,
          currency: found.currency,
          total: found.totalAmount.toDouble(),
          deposit: found.depositRequired.toDouble(),
          depositHoldHours: found.depositHoldHours,
          quotes: [
            for (final quote in found.lines)
              LineQuote(
                price: quote.price.toDouble(),
                durationMinutes: quote.durationMinutes,
              ),
          ],
          startsNow: found.startsNow,
          walkInMaxWaitMinutes: found.walkInMaxWaitMinutes,
          clientBookings: [
            for (final booking in found.clientBookings)
              ClientBooking(
                startMinute: branch.minuteOfDay(booking.startsAt),
                endMinute: branch.minuteOfDay(booking.endsAt),
                professionalIds: booking.professionalIds,
              ),
          ],
          slots: [
            for (final slot in found.slots)
              BookingSlot(
                startMinute: branch.minuteOfDay(slot.startsAt),
                endMinute: branch.minuteOfDay(slot.endsAt),
                lines: [
                  for (final line in slot.lines)
                    SlotLine(
                      startsAt: line.startsAt.toUtc(),
                      startMinute: branch.minuteOfDay(line.startsAt),
                      endMinute: branch.minuteOfDay(line.endsAt),
                      roomId: line.roomId,
                      roomName: line.roomName,
                    ),
                ],
              ),
          ],
        );
      });

  @override
  Future<Uri> rescheduleNotice(String appointmentId) => _guarded(() async {
    final notice = await _client.send(
      (api) => api.getAppMessagesApi().getRescheduleNotice(id: appointmentId),
    );
    return Uri.parse(notice.whatsappUrl);
  });

  Future<ClosedDay?> _closed(String branchId, String day) async {
    final calendar = await _client.send(
      (api) => api.getAppBranchesApi().getBranchCalendar(
        id: branchId,
        from: day,
        to: day,
      ),
    );
    final branchDay = calendar.single;
    return branchDay.status == dto.BranchDayStatus.OPEN
        ? null
        : ClosedDay(
            holiday: branchDay.status == dto.BranchDayStatus.HOLIDAY,
            occasion: branchDay.occasion,
          );
  }

  @override
  Future<String> book({
    required String clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    String? notes,
  }) => _guarded(() async {
    final booked = await _client.send(
      (api) => api.getAppAppointmentsApi().bookAppointment(
        appointmentRequest: dto.AppointmentRequest(
          clientId: clientId,
          notes: notes,
          lines: _lines(lines, slot),
        ),
      ),
    );
    return booked.id;
  });

  /// Cada servicio en su hueco, con la cabina que el servidor propuso.
  static List<dto.AppointmentLineRequest> _lines(
    List<BookingLine> lines,
    BookingSlot slot,
  ) => [
    for (final (index, line) in lines.indexed)
      dto.AppointmentLineRequest(
        serviceId: line.service.id,
        variantId: line.variant?.id,
        professionalId: line.professional.id,
        roomId: slot.lines[index].roomId,
        startsAt: slot.lines[index].startsAt,
      ),
  ];

  @override
  Future<String> attendNow({
    required String? clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    String? notes,
  }) => _guarded(() async {
    final attended = await _client.send(
      (api) => api.getAppAppointmentsApi().bookWalkIn(
        appointmentRequest: dto.AppointmentRequest(
          clientId: clientId,
          notes: notes,
          lines: _lines(lines, slot),
        ),
      ),
    );
    return attended.id;
  });

  @override
  Future<BookingSeries> bookSeries({
    required String clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    required Repeat repeat,
    String? notes,
  }) => _guarded(() async {
    final branch = await _branches.main();
    final series = await _client.send(
      (api) => api.getAppAppointmentsApi().bookRecurringAppointment(
        recurringAppointmentRequest: dto.RecurringAppointmentRequest(
          clientId: clientId,
          notes: notes,
          lines: _lines(lines, slot),
          everyWeeks: repeat.everyWeeks,
          occurrences: repeat.occurrences,
        ),
      ),
    );
    SeriesOccurrence at(DateTime startsAt, [BookingFailureReason? notBooked]) {
      final local = branch.wallClock(startsAt);
      return SeriesOccurrence(
        day: DateTime.utc(local.year, local.month, local.day),
        startMinute: branch.minuteOfDay(startsAt),
        notBooked: notBooked,
      );
    }

    final byDate = [
      for (final booked in series.booked)
        (booked.startsAt, at(booked.startsAt)),
      for (final skipped in series.skipped)
        (
          skipped.startsAt,
          at(
            skipped.startsAt,
            _reasons[skipped.code] ?? BookingFailureReason.unexpected,
          ),
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return BookingSeries(
      firstAppointmentId: series.booked.first.id,
      occurrences: [for (final (_, occurrence) in byDate) occurrence],
    );
  });

  @override
  Future<void> addToWaitlist({
    required String clientId,
    required BookingLine line,
    required DateTime from,
    required DateTime to,
    String? notes,
  }) => _guarded(() async {
    await _client.send(
      (api) => api.getAppAgendaApi().addWaitlistEntry(
        waitlistEntryRequest: dto.WaitlistEntryRequest(
          clientId: clientId,
          serviceId: line.service.id,
          variantId: line.variant?.id,
          professionalId: line.professional.id,
          preferredFrom: Branch.dateText(from),
          preferredTo: Branch.dateText(to),
          notes: notes,
        ),
      ),
    );
  });

  @override
  Future<List<WaitlistEntry>> waitlist() => _guarded(() async {
    // Una detrás de otra: en paralelo, un fallo llegaría envuelto y sin traducir.
    final entries = await _client.send(
      (api) => api.getAppAgendaApi().listWaitlist(
        status: dto.WaitlistStatus.WAITING,
      ),
    );
    // La entrada solo trae identificadores: los nombres salen del catálogo de hoy.
    final catalog = entries.isEmpty ? null : await loadCatalog();
    final services = {
      for (final service in catalog?.services ?? const <ServiceOption>[])
        service.id: service.name,
    };
    final professionals = {
      for (final one in catalog?.professionals ?? const <BookingProfessional>[])
        one.id: one.fullName,
    };
    return [
      for (final entry in entries)
        WaitlistEntry(
          id: entry.id,
          client: ClientSummary(
            id: entry.client.id,
            fullName: entry.client.fullName ?? '',
            phone: entry.client.phone ?? '',
            fullRegistration: false,
          ),
          serviceName: services[entry.serviceId],
          professionalName: professionals[entry.professionalId],
          from: DateTime.parse(entry.preferredFrom),
          to: DateTime.parse(entry.preferredTo),
          notes: entry.notes,
        ),
    ];
  });

  @override
  Future<Set<String>> waitlistFitting({
    required DateTime day,
    required Map<String, String> professionalByService,
  }) => _guarded(() async {
    final fitting = <String>{};
    // Un servicio detrás de otro: en paralelo, un fallo llegaría envuelto y sin traducir.
    for (final MapEntry(key: serviceId, value: professionalId)
        in professionalByService.entries) {
      final entries = await _client.send(
        (api) => api.getAppAgendaApi().listWaitlist(
          status: dto.WaitlistStatus.WAITING,
          date: Branch.dateText(day),
          serviceId: serviceId,
        ),
      );
      for (final entry in entries) {
        // Quien pidió a otra profesional no encaja en el hueco de esta.
        final wanted = entry.professionalId;
        if (wanted == null || wanted == professionalId) {
          fitting.add(entry.id);
        }
      }
    }
    return fitting;
  });

  @override
  Future<void> stopWaiting(String entryId) => _guarded(
    () => _client.send(
      (api) => api.getAppAgendaApi().cancelWaitlistEntry(id: entryId),
    ),
  );

  @override
  Future<void> markWaitlistBooked(String entryId, String appointmentId) =>
      _guarded(
        () => _client.send(
          (api) => api.getAppAgendaApi().markWaitlistEntryBooked(
            id: entryId,
            waitlistBookingRequest: dto.WaitlistBookingRequest(
              appointmentId: appointmentId,
            ),
          ),
        ),
      );

  static ClientSummary _summary(dto.ClientSummaryResponse client) =>
      ClientSummary(
        id: client.id,
        fullName: client.fullName,
        phone: client.phone,
        documentNumber: client.identityDocumentNumber,
        fullRegistration:
            client.registrationLevel == dto.ClientRegistrationLevel.FULL,
        tags: [
          for (final tag in client.tags)
            (name: tag.name, color: tagColorOf(tag.color)),
        ],
      );

  Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const BookingFailure(BookingFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw BookingFailure(
        _reasons[rejection.code] ?? BookingFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const BookingFailure(BookingFailureReason.unexpected);
    }
  }
}
