import 'agenda_appointment.dart';
import 'agenda_column.dart';
import 'agenda_entry.dart';
import 'agenda_entry_state.dart';
import 'agenda_room.dart';
import 'appointment_status.dart';
import 'day_opening.dart';
import 'minute_span.dart';
import 'offline_action.dart';

/// Un día de la agenda, por profesional.
class AgendaDay {
  const AgendaDay({
    required this.opening,
    required this.columns,
    required this.appointments,
    this.rooms = const [],
  });

  /// Lo que se muestra de un día en el que no hay nada que pintar: de 9:00 a 18:00.
  static const _fallbackSpan = MinuteSpan(9 * 60, 18 * 60);

  /// Lo que el centro hace ese día: si abre, cuándo y qué tiene de particular.
  final DayOpening opening;

  /// Profesionales que trabajan ese día o que tienen algo en su agenda, por nombre.
  final List<AgendaColumn> columns;

  /// Los espacios del centro con lo que los ocupa ese día, en su orden. Vacío si el centro
  /// no tiene espacios: entonces no hay vista por espacio.
  final List<AgendaRoom> rooms;

  /// Las citas del día que ocupan agenda, enteras, para abrir su detalle.
  final List<AgendaAppointment> appointments;

  /// Quien ha llegado y aún no ha pasado: ninguno de sus servicios ha empezado. Por la
  /// hora de su cita.
  List<AgendaAppointment> get waiting => _byHour(
    appointments.where(
      (appointment) => appointment.visit == VisitStatus.arrived,
    ),
  );

  /// Quien ya ha terminado y aún no ha pagado lo que se le hizo. Por la hora de su cita.
  List<AgendaAppointment> get toCharge =>
      _byHour(appointments.where((appointment) => appointment.toCharge));

  /// No queda nada por hacer hoy en el centro: hubo citas, todas han terminado y están
  /// cobradas. Es el momento de cerrar la caja.
  bool get over =>
      appointments.isNotEmpty &&
      appointments.every(
        (appointment) =>
            appointment.visit == VisitStatus.completed && !appointment.toCharge,
      );

  static List<AgendaAppointment> _byHour(Iterable<AgendaAppointment> found) =>
      found.toList()..sort((a, b) => a.span.start.compareTo(b.span.start));

  /// La cita con ese identificador; `null` si ya no está en el día (se canceló, no se
  /// presentó o se llevó a otro).
  AgendaAppointment? appointment(String id) {
    for (final appointment in appointments) {
      if (appointment.id == id) {
        return appointment;
      }
    }
    return null;
  }

  /// El mismo día con algo que se ha apuntado sin conexión ya hecho: es lo que se ve hasta
  /// que el servidor lo confirme. Lo que no encuentra, lo deja como estaba.
  AgendaDay applying(OfflineAction action) {
    final current = appointment(action.appointmentId);
    if (current == null) {
      return this;
    }
    final services = [
      for (final service in current.services)
        service.lineId != action.lineId
            ? service
            : service.withStatus(switch (action.kind) {
                OfflineActionKind.arrived => service.status,
                OfflineActionKind.lineStarted => LineStatus.inProgress,
                OfflineActionKind.lineFinished => LineStatus.completed,
              }),
    ];
    final visit = switch (action.kind) {
      OfflineActionKind.arrived => VisitStatus.arrived,
      OfflineActionKind.lineStarted => VisitStatus.inProgress,
      // Acabado el último, la visita está hecha.
      OfflineActionKind.lineFinished =>
        services.every((service) => service.resolved)
            ? VisitStatus.completed
            : VisitStatus.inProgress,
    };
    final advanced = current.advanced(visit: visit, services: services);
    // El mismo servicio, en su columna y en la de su espacio, con el estado nuevo.
    AgendaEntry moved(AgendaEntry entry) => entry.appointmentId != advanced.id
        ? entry
        : entry.withState(
            AgendaEntryState.of(
              visit: visit,
              line: services
                  .firstWhere((service) => service.lineId == entry.lineId)
                  .status,
              payment: advanced.payment,
              // Lo que faltaba por firmar sigue faltando hasta que el servidor diga
              // otra cosa.
              awaitsConsent: entry.state == AgendaEntryState.toSign,
            ),
          );
    return AgendaDay(
      opening: opening,
      appointments: [
        for (final one in appointments) one.id == advanced.id ? advanced : one,
      ],
      columns: [
        for (final column in columns)
          AgendaColumn(
            professional: column.professional,
            shifts: column.shifts,
            blocks: column.blocks,
            entries: [for (final entry in column.entries) moved(entry)],
          ),
      ],
      rooms: [
        for (final room in rooms)
          AgendaRoom(
            id: room.id,
            name: room.name,
            color: room.color,
            blocks: room.blocks,
            entries: [for (final entry in room.entries) moved(entry)],
          ),
      ],
    );
  }

  /// El tramo que hay que pintar para que quepa todo: la apertura, los turnos, las citas y
  /// los bloqueos, redondeado a horas enteras.
  MinuteSpan get visibleSpan {
    final spans = [
      ?opening.span,
      for (final column in columns) ...[
        ...column.shifts,
        for (final entry in column.entries) entry.span,
        for (final block in column.blocks) block.span,
      ],
      // Un espacio puede estar bloqueado a una hora en la que no hay nada más.
      for (final room in rooms)
        for (final block in room.blocks) block.span,
    ];
    if (spans.isEmpty) {
      return _fallbackSpan;
    }
    final start = spans.map((span) => span.start).reduce(_min);
    final end = spans.map((span) => span.end).reduce(_max);
    return MinuteSpan((start ~/ 60) * 60, ((end + 59) ~/ 60) * 60);
  }

  static int _min(int a, int b) => a < b ? a : b;

  static int _max(int a, int b) => a > b ? a : b;
}
