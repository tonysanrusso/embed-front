import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/branch_directory.dart';
import '../../../core/api/tag_color.dart';

import 'package:timezone/timezone.dart' as tz;

import '../domain/model/agenda_appointment.dart';
import '../domain/model/agenda_block.dart';
import '../domain/model/agenda_column.dart';
import '../domain/model/agenda_day.dart';
import '../domain/model/agenda_entry.dart';
import '../domain/model/agenda_entry_state.dart';
import '../domain/model/agenda_week.dart';
import '../domain/model/appointment_service.dart';
import '../domain/model/appointment_status.dart';
import '../domain/model/day_opening.dart';
import '../domain/model/minute_span.dart';
import '../domain/model/professional.dart';

/// Compone la agenda de un día a partir de lo que devuelve la API.
///
/// La API da las citas con identificadores e instantes; aquí se les pone el nombre del
/// servicio y de la profesional y se pasan a la hora local de la sede. Es el único sitio
/// de la agenda que conoce los DTO generados y la zona horaria.
class AgendaDayAssembler {
  AgendaDayAssembler({required this.day, required tz.Location location})
    : _location = location,
      _dayStart = tz.TZDateTime(location, day.year, day.month, day.day);

  static const _minutesInDay = 24 * 60;

  final DateTime day;
  final tz.Location _location;
  final tz.TZDateTime _dayStart;

  AgendaDay assemble({
    required List<dto.ProfessionalResponse> professionals,
    required List<dto.WorkDayResponse> workDays,
    required List<dto.ServiceSummaryResponse> services,
    required List<dto.AppointmentResponse> appointments,
    required List<dto.EmployeeBlockResponse> blocks,
    required dto.BranchDayResponse branchDay,
    required Set<String> awaitingConsent,
  }) {
    final serviceNames = {
      for (final service in services) service.id: service.name,
    };
    final shifts = <String, List<MinuteSpan>>{
      for (final workDay in workDays)
        if (workDay.status == dto.WorkDayStatus.WORKING)
          workDay.employeeId: [
            for (final segment in workDay.segments)
              MinuteSpan(_clock(segment.startsAt), _clock(segment.endsAt)),
          ],
    };
    final professionalNames = {
      for (final professional in professionals)
        professional.id: professional.fullName,
    };
    final entries = <String, List<AgendaEntry>>{};
    final details = <AgendaAppointment>[];
    for (final appointment in appointments) {
      final visit = _visit(appointment.visitStatus);
      if (visit == null) {
        continue;
      }
      details.add(
        AgendaAppointment(
          id: appointment.id,
          clientId: appointment.client?.id,
          clientName: appointment.client?.fullName,
          clientPhone: appointment.client?.phone,
          clientTags: [
            for (final tag
                in appointment.client?.tags ?? const <dto.ClientTagResponse>[])
              (name: tag.name, color: tagColorOf(tag.color)),
          ],
          visit: visit,
          payment: _payment(appointment.paymentStatus),
          span: _span(appointment.startsAt, appointment.endsAt),
          currency: appointment.currency,
          total: appointment.totalAmount.toDouble(),
          deposit: appointment.depositRequired.toDouble(),
          depositDue: switch (appointment.depositDueAt) {
            null => null,
            final dueAt => _wallClock(dueAt),
          },
          notes: appointment.notes,
          walkIn: appointment.origin == dto.AppointmentOrigin.WALK_IN,
          services: [
            for (final line in [
              ...appointment.lines,
            ]..sort((a, b) => a.plannedStart.compareTo(b.plannedStart)))
              AppointmentService(
                lineId: line.id,
                serviceId: line.serviceId,
                variantId: line.variantId,
                serviceName: _named(serviceNames, line),
                professionalId: line.professionalId,
                professionalName: professionalNames[line.professionalId] ?? '',
                roomName: line.roomName,
                startMinute: _minuteOf(line.plannedStart),
                price: line.price.toDouble(),
                status: _line(line.status),
                requiresConsent: line.requiresConsent,
              ),
          ],
        ),
      );
      for (final line in appointment.lines) {
        // Un servicio añadido en caja cuenta en el importe, pero no ocupa agenda.
        if (line.unbooked ?? false) {
          continue;
        }
        final span = _lineSpan(line);
        entries
            .putIfAbsent(line.professionalId, () => [])
            .add(
              AgendaEntry(
                appointmentId: appointment.id,
                lineId: line.id,
                span: span,
                serviceName: _named(serviceNames, line),
                clientName: appointment.client?.fullName,
                state: AgendaEntryState.of(
                  visit: visit,
                  line: _line(line.status),
                  payment: _payment(appointment.paymentStatus),
                  awaitsConsent: awaitingConsent.contains(line.id),
                ),
                // Las esperas que quedan dentro de lo que ocupa: terminado antes, ya no hay más.
                waits: [
                  for (final phase in line.phases)
                    if (phase.type == dto.PhaseType.WAIT)
                      if (_span(phase.startsAt, phase.endsAt) case final wait
                          when wait.start < span.end)
                        MinuteSpan(wait.start, _min(wait.end, span.end)),
                ],
              ),
            );
      }
    }
    final blocksOf = <String, List<AgendaBlock>>{};
    for (final block in blocks) {
      blocksOf
          .putIfAbsent(block.employeeId, () => [])
          .add(
            AgendaBlock(
              id: block.id,
              span: _span(block.startsAt, block.endsAt),
              reason: block.reason,
            ),
          );
    }

    return AgendaDay(
      opening: _opening(branchDay),
      columns: [
        for (final professional in professionals)
          if (shifts.containsKey(professional.id) ||
              entries.containsKey(professional.id) ||
              blocksOf.containsKey(professional.id))
            AgendaColumn(
              professional: Professional(
                id: professional.id,
                fullName: professional.fullName,
                color: _color(professional.color),
              ),
              shifts: shifts[professional.id] ?? const [],
              entries: (entries[professional.id] ?? [])
                ..sort((a, b) => a.span.start.compareTo(b.span.start)),
              blocks: blocksOf[professional.id] ?? const [],
            ),
      ],
      appointments: details,
    );
  }

  /// Cómo se lee un servicio de una cita: su nombre y, si lleva variante, cuál. Quien lo
  /// hace necesita saber las dos cosas: no es lo mismo «axilas» que «piernas completas».
  static String _named(
    Map<String, String> serviceNames,
    dto.AppointmentLineResponse line,
  ) {
    final service = serviceNames[line.serviceId] ?? '';
    final variant = line.variantName;
    return variant == null ? service : '$service · $variant';
  }

  /// Lo que el centro hace ese día, tal como lo dice el servidor: el horario de la semana
  /// con los cierres, los feriados y los días con horario propio ya aplicados.
  DayOpening _opening(dto.BranchDayResponse branchDay) => DayOpening(
    kind: switch (branchDay.status) {
      dto.BranchDayStatus.OPEN => DayOpeningKind.open,
      dto.BranchDayStatus.CLOSED => DayOpeningKind.closed,
      dto.BranchDayStatus.CLOSURE => DayOpeningKind.closure,
      dto.BranchDayStatus.HOLIDAY => DayOpeningKind.holiday,
    },
    hours: [
      for (final slot in branchDay.slots)
        MinuteSpan(_clock(slot.opensAt), _clock(slot.closesAt)),
    ],
    ownHours: branchDay.ownHours,
    occasion: branchDay.occasion,
  );

  /// Un tramo entre dos instantes, recortado a este día.
  /// Un instante como se lee en el reloj de la sede: su día y su hora, sin zona.
  DateTime _wallClock(DateTime instant) {
    final local = tz.TZDateTime.from(instant, _location);
    return DateTime(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
    );
  }

  MinuteSpan _span(DateTime start, DateTime end) =>
      MinuteSpan(_minuteOf(start), _minuteOf(end));

  /// Lo que un servicio ocupa en la columna: lo previsto, o hasta su fin real si terminó
  /// antes, igual que en el servidor, que deja libre el resto. Terminado antes incluso de
  /// su hora, se queda en su hora sin ocupar nada.
  MinuteSpan _lineSpan(dto.AppointmentLineResponse line) {
    final planned = _span(line.plannedStart, line.plannedEnd);
    final actualEnd = line.actualEnd;
    if (line.status != dto.AppointmentLineStatus.COMPLETED ||
        actualEnd == null) {
      return planned;
    }
    final end = _minuteOf(actualEnd);
    return end < planned.end
        ? MinuteSpan(planned.start, _max(end, planned.start))
        : planned;
  }

  static int _min(int a, int b) => a < b ? a : b;
  static int _max(int a, int b) => a > b ? a : b;

  int _minuteOf(DateTime instant) => tz.TZDateTime.from(
    instant,
    _location,
  ).difference(_dayStart).inMinutes.clamp(0, _minutesInDay);

  /// Minutos desde la medianoche de una hora local `HH:mm`.
  static int _clock(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  /// Un color `#RRGGBB` como 0xAARRGGBB opaco.
  static int? _color(String? hex) =>
      hex == null ? null : 0xFF000000 | int.parse(hex.substring(1), radix: 16);

  /// `null` para las citas que ya no ocupan agenda.
  static VisitStatus? _visit(dto.VisitStatus status) => switch (status) {
    dto.VisitStatus.PENDING_DEPOSIT => VisitStatus.pendingDeposit,
    dto.VisitStatus.BOOKED => VisitStatus.booked,
    dto.VisitStatus.CONFIRMED => VisitStatus.confirmed,
    dto.VisitStatus.ARRIVED => VisitStatus.arrived,
    dto.VisitStatus.IN_PROGRESS => VisitStatus.inProgress,
    dto.VisitStatus.COMPLETED => VisitStatus.completed,
    // Una visita en la que no se hizo nada tampoco: su sitio es la ficha de la clienta.
    dto.VisitStatus.NOT_PERFORMED ||
    dto.VisitStatus.CANCELLED_ON_TIME ||
    dto.VisitStatus.CANCELLED_LATE ||
    dto.VisitStatus.NO_SHOW => null,
  };

  static LineStatus _line(dto.AppointmentLineStatus status) => switch (status) {
    dto.AppointmentLineStatus.PENDING => LineStatus.pending,
    dto.AppointmentLineStatus.IN_PROGRESS => LineStatus.inProgress,
    dto.AppointmentLineStatus.COMPLETED => LineStatus.completed,
    dto.AppointmentLineStatus.NOT_PERFORMED => LineStatus.notPerformed,
  };

  static PaymentStatus _payment(dto.AppointmentPaymentStatus status) =>
      switch (status) {
        dto.AppointmentPaymentStatus.UNPAID => PaymentStatus.unpaid,
        dto.AppointmentPaymentStatus.DEPOSIT_PAID => PaymentStatus.depositPaid,
        dto.AppointmentPaymentStatus.PAID => PaymentStatus.paid,
      };
}

/// Compone una semana a partir de lo que la API devuelve de un tirón para sus siete días:
/// reparte cada cosa en su día y deja que [AgendaDayAssembler] componga cada uno.
class AgendaWeekAssembler {
  const AgendaWeekAssembler({required this.monday, required this.location});

  /// El lunes de la semana (medianoche UTC de esa fecha).
  final DateTime monday;
  final tz.Location location;

  AgendaWeek assemble({
    required List<dto.ProfessionalResponse> professionals,
    required List<dto.WorkDayResponse> workDays,
    required List<dto.ServiceSummaryResponse> services,
    required List<dto.AppointmentResponse> appointments,
    required List<dto.EmployeeBlockResponse> blocks,
    required List<dto.BranchDayResponse> branchDays,
    required Set<String> awaitingConsent,
  }) {
    return AgendaWeek(
      monday: monday,
      days: [
        for (var index = 0; index < AgendaWeek.length; index++)
          _day(
            DateTime.utc(monday.year, monday.month, monday.day + index),
            professionals: professionals,
            workDays: workDays,
            services: services,
            appointments: appointments,
            blocks: blocks,
            branchDays: branchDays,
            awaitingConsent: awaitingConsent,
          ),
      ],
    );
  }

  AgendaDay _day(
    DateTime day, {
    required List<dto.ProfessionalResponse> professionals,
    required List<dto.WorkDayResponse> workDays,
    required List<dto.ServiceSummaryResponse> services,
    required List<dto.AppointmentResponse> appointments,
    required List<dto.EmployeeBlockResponse> blocks,
    required List<dto.BranchDayResponse> branchDays,
    required Set<String> awaitingConsent,
  }) {
    final date = Branch.dateText(day);
    final start = tz.TZDateTime(location, day.year, day.month, day.day);
    final end = tz.TZDateTime(location, day.year, day.month, day.day + 1);
    return AgendaDayAssembler(day: day, location: location).assemble(
      professionals: professionals,
      workDays: [
        for (final workDay in workDays)
          if (workDay.date == date) workDay,
      ],
      services: services,
      // Una cita es del día en que empieza, en el reloj de la sede.
      appointments: [
        for (final appointment in appointments)
          if (!appointment.startsAt.isBefore(start) &&
              appointment.startsAt.isBefore(end))
            appointment,
      ],
      // Un bloqueo sale en cada día que toca.
      blocks: [
        for (final block in blocks)
          if (block.startsAt.isBefore(end) && block.endsAt.isAfter(start))
            block,
      ],
      branchDay: branchDays.firstWhere((branchDay) => branchDay.date == date),
      awaitingConsent: awaitingConsent,
    );
  }
}
