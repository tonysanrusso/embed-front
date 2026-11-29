import 'package:embed_staff/features/booking/domain/model/client_booking.dart';
import 'package:embed_staff/features/booking/domain/model/closed_day.dart';
import 'package:embed_staff/features/booking/domain/model/appointment_to_move.dart';
import 'package:embed_staff/features/booking/domain/model/booking_catalog.dart';
import 'package:embed_staff/features/booking/domain/model/booking_failure.dart';
import 'package:embed_staff/features/booking/domain/model/booking_line.dart';
import 'package:embed_staff/features/booking/domain/model/booking_offer.dart';
import 'package:embed_staff/features/booking/domain/model/booking_professional.dart';
import 'package:embed_staff/features/booking/domain/model/booking_series.dart';
import 'package:embed_staff/features/booking/domain/model/booking_slot.dart';
import 'package:embed_staff/features/booking/domain/model/client_summary.dart';
import 'package:embed_staff/features/booking/domain/model/line_quote.dart';
import 'package:embed_staff/features/booking/domain/model/move_line.dart';
import 'package:embed_staff/features/booking/domain/model/service_choices.dart';
import 'package:embed_staff/features/booking/domain/model/service_option.dart';
import 'package:embed_staff/features/booking/domain/model/slot_line.dart';
import 'package:embed_staff/features/booking/domain/model/variant_option.dart';
import 'package:embed_staff/features/booking/domain/model/waitlist_entry.dart';
import 'package:embed_staff/features/booking/domain/port/booking_gateway.dart';

/// Miércoles 18 de noviembre de 2026.
final wednesday = DateTime.utc(2026, 11, 18);

const camila = ClientSummary(
  id: 'camila',
  fullName: 'Camila Paredes Ríos',
  phone: '+51987654321',
  documentNumber: '45678912',
  fullRegistration: true,
  tags: [(name: 'Sensible al dolor', color: 0xFF8F2F23)],
);

const marta = BookingProfessional(id: 'marta', fullName: 'Marta Díaz');
const lucia = BookingProfessional(id: 'lucia', fullName: 'Lucía Fernández');

/// Solo lo hace Marta y no tiene variantes: con tocarlo basta.
const manicure = ServiceOption(
  id: 'manicure',
  name: 'Manicure semipermanente',
  basePrice: 65,
  currency: 'PEN',
  durationMinutes: 45,
  hasVariants: false,
  walkInAllowed: true,
);

/// Lo hacen las dos y hay que elegir la zona.
const laser = ServiceOption(
  id: 'laser',
  name: 'Depilación láser',
  basePrice: 120,
  currency: 'PEN',
  hasVariants: true,
  // Lleva consentimiento: pide ficha.
  walkInAllowed: false,
);

const legs = VariantOption(id: 'legs', name: 'Piernas completas');

/// Un hueco de un solo servicio que empieza a esa hora y dura 45 minutos, en la cabina 2.
BookingSlot slotAt(int minute) => BookingSlot(
  startMinute: minute,
  endMinute: minute + 45,
  lines: [
    SlotLine(
      startsAt: DateTime.utc(2026, 11, 18, 5).add(Duration(minutes: minute)),
      startMinute: minute,
      endMinute: minute + 45,
      roomId: 'room-2',
      roomName: 'Cabina 2',
    ),
  ],
);

/// Un servidor de mentira para reservar: una clienta, dos servicios y dos profesionales.
class FakeBookingGateway implements BookingGateway {
  /// Clientas que ya existen.
  final clients = <ClientSummary>[camila];

  /// Quién trabaja en el centro, y quién de ellas hace el láser.
  List<BookingProfessional> professionals = const [marta, lucia];
  Set<String> laserBy = const {'marta', 'lucia'};

  /// Con qué servicios se han pedido las horas de una cita que se cambia, y con cuáles
  /// se ha guardado cada cambio.
  final searchedLines = <List<MoveLine>>[];
  final movedLines = <List<MoveLine>>[];

  /// Otra tablet ha ocupado también la hora que la cita tenía.
  bool moveSlotGone = false;

  /// El centro no abre el día que se pida, y por qué.
  ClosedDay? closed;

  /// Horas libres del día, en minutos desde la medianoche de la sede.
  List<int> freeMinutes = [
    9 * 60,
    11 * 60,
    11 * 60 + 15,
    13 * 60,
    15 * 60 + 30,
  ];

  /// Adelanto que pide la cita.
  double deposit = 0;

  /// Las otras citas que la clienta ya tiene el día que se mira.
  List<ClientBooking> clientBookings = const [];

  /// Lo que falla la siguiente llamada, si se pone.
  BookingFailure? failure;

  /// Textos buscados, altas hechas y citas reservadas, en orden.
  final searches = <String>[];
  final registered = <ClientSummary>[];
  final booked =
      <({String clientId, List<BookingLine> lines, BookingSlot slot})>[];

  /// Citas movidas, en orden.
  final moved = <({String appointmentId, BookingSlot slot})>[];

  /// Días en los que se han pedido huecos.
  final searchedDays = <DateTime>[];

  /// Al atender sin cita: el minuto de ahora, si la cita cabe ya; `null` si no cabe.
  int? nowMinute = 10 * 60 + 7;

  /// Las atenciones sin cita registradas, y las citas que se repiten, en orden.
  final attended =
      <({String? clientId, List<BookingLine> lines, BookingSlot slot})>[];
  final series = <({String clientId, BookingSlot slot, Repeat repeat})>[];

  /// Qué citas de una serie no caben, por su posición (la primera es la 0).
  Set<int> seriesSkipped = {};

  void _failIfAsked() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<List<ClientSummary>> searchClients(String text) async {
    searches.add(text);
    _failIfAsked();
    final wanted = text.toLowerCase();
    return [
      for (final client in clients)
        if (client.fullName.toLowerCase().contains(wanted) ||
            client.phone.contains(wanted))
          client,
    ];
  }

  @override
  Future<List<ClientSummary>> findDuplicates(String phone) async {
    _failIfAsked();
    return [
      for (final client in clients)
        if (client.phone == phone) client,
    ];
  }

  @override
  Future<ClientSummary> registerClient({
    required String fullName,
    required String phone,
  }) async {
    _failIfAsked();
    final client = ClientSummary(
      id: 'nueva-${registered.length + 1}',
      fullName: fullName,
      phone: phone,
      fullRegistration: false,
    );
    registered.add(client);
    clients.add(client);
    return client;
  }

  @override
  Future<BookingCatalog> loadCatalog() async {
    _failIfAsked();
    return BookingCatalog(
      services: const [manicure, laser],
      professionals: professionals,
    );
  }

  @override
  Future<ServiceChoices> serviceChoices(String serviceId) async {
    _failIfAsked();
    return serviceId == manicure.id
        ? const ServiceChoices(professionalIds: {'marta'}, variants: [])
        : ServiceChoices(professionalIds: laserBy, variants: const [legs]);
  }

  @override
  Future<BookingOffer> findSlots({
    required DateTime day,
    required String? clientId,
    required List<BookingLine> lines,
    required bool fromNow,
  }) async {
    searchedDays.add(day);
    _failIfAsked();
    final now = fromNow ? nowMinute : null;
    final quotes = [
      for (final line in lines)
        LineQuote(price: line.service.basePrice, durationMinutes: 45),
    ];
    return BookingOffer(
      closed: closed,
      currency: 'PEN',
      total: quotes.fold(0, (sum, quote) => sum + quote.price),
      deposit: deposit,
      depositHoldHours: 24,
      walkInMaxWaitMinutes: 30,
      quotes: quotes,
      startsNow: now != null,
      clientBookings: clientBookings,
      slots: closed != null
          ? const []
          : [if (now != null) slotAt(now), ...freeMinutes.map(slotAt)],
    );
  }

  /// Las citas de las que se ha pedido el aviso de cambio.
  final noticesAsked = <String>[];

  @override
  Future<Uri> rescheduleNotice(String appointmentId) async {
    _failIfAsked();
    noticesAsked.add(appointmentId);
    return Uri.parse(
      'https://wa.me/51987654321?text=Tu%20cita%20ha%20cambiado',
    );
  }

  @override
  Future<String> attendNow({
    required String? clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    String? notes,
  }) async {
    _failIfAsked();
    attended.add((clientId: clientId, lines: lines, slot: slot));
    return 'atencion${attended.length}';
  }

  @override
  Future<BookingSeries> bookSeries({
    required String clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    required Repeat repeat,
    String? notes,
  }) async {
    _failIfAsked();
    series.add((clientId: clientId, slot: slot, repeat: repeat));
    return BookingSeries(
      firstAppointmentId: 'serie${series.length}',
      occurrences: [
        for (var index = 0; index < repeat.occurrences; index++)
          SeriesOccurrence(
            day: wednesday.add(Duration(days: 7 * repeat.everyWeeks * index)),
            startMinute: slot.startMinute,
            notBooked: seriesSkipped.contains(index)
                ? BookingFailureReason.slotGone
                : null,
          ),
      ],
    );
  }

  @override
  Future<String> book({
    required String clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    String? notes,
  }) async {
    _failIfAsked();
    // Como en el servidor: una hora que ya no está libre no se reserva.
    if (!freeMinutes.contains(slot.startMinute)) {
      throw const BookingFailure(BookingFailureReason.slotGone);
    }
    booked.add((clientId: clientId, lines: lines, slot: slot));
    return 'cita${booked.length}';
  }

  /// Quienes esperan un hueco, lo que se ha apuntado y lo que ha salido de la lista.
  List<WaitlistEntry> waiting = [];
  final waitlisted =
      <
        ({
          String clientId,
          BookingLine line,
          DateTime from,
          DateTime to,
          String? notes,
        })
      >[];
  final stopped = <String>[];
  final waitlistBooked = <(String, String)>[];

  @override
  Future<void> addToWaitlist({
    required String clientId,
    required BookingLine line,
    required DateTime from,
    required DateTime to,
    String? notes,
  }) async {
    _failIfAsked();
    waitlisted.add((
      clientId: clientId,
      line: line,
      from: from,
      to: to,
      notes: notes,
    ));
  }

  @override
  Future<List<WaitlistEntry>> waitlist() async => waiting;

  /// Quiénes encajan en el hueco que se pregunte, y lo que se ha preguntado.
  Set<String> fitting = {};
  final askedFitting = <({DateTime day, Map<String, String> services})>[];

  @override
  Future<Set<String>> waitlistFitting({
    required DateTime day,
    required Map<String, String> professionalByService,
  }) async {
    _failIfAsked();
    askedFitting.add((day: day, services: professionalByService));
    return fitting;
  }

  @override
  Future<void> stopWaiting(String entryId) async {
    _failIfAsked();
    stopped.add(entryId);
    waiting = [
      for (final entry in waiting)
        if (entry.id != entryId) entry,
    ];
  }

  @override
  Future<void> markWaitlistBooked(String entryId, String appointmentId) async {
    waitlistBooked.add((entryId, appointmentId));
    waiting = [
      for (final entry in waiting)
        if (entry.id != entryId) entry,
    ];
  }

  @override
  Future<BookingOffer> findMoveSlots({
    required DateTime day,
    required AppointmentToMove appointment,
    required List<MoveLine> lines,
  }) async {
    searchedDays.add(day);
    searchedLines.add(lines);
    _failIfAsked();
    // Como en el servidor: el hueco que la cita ocupa hoy cuenta como libre, y el
    // servicio que sigue igual conserva su precio; los demás van al de hoy.
    final minutes = {
      ...freeMinutes,
      if (day == appointment.day) appointment.startMinute,
    }.toList()..sort();
    final quotes = [
      for (final line in lines)
        LineQuote(
          price: appointment.lines.any(line.sameAs) ? 65 : 80,
          durationMinutes: 45,
        ),
    ];
    return BookingOffer(
      currency: 'PEN',
      total: quotes.fold(0, (total, quote) => total + quote.price),
      deposit: 0,
      depositHoldHours: 24,
      walkInMaxWaitMinutes: 30,
      quotes: quotes,
      clientBookings: clientBookings,
      slots: minutes.map(slotAt).toList(),
    );
  }

  @override
  Future<void> move({
    required AppointmentToMove appointment,
    required List<MoveLine> lines,
    required BookingSlot slot,
  }) async {
    _failIfAsked();
    // Su propia hora le sigue valiendo si lo que cambia son los servicios.
    final own = slot.startMinute == appointment.startMinute && !moveSlotGone;
    if (!freeMinutes.contains(slot.startMinute) && !own) {
      throw const BookingFailure(BookingFailureReason.slotGone);
    }
    moved.add((appointmentId: appointment.appointmentId, slot: slot));
    movedLines.add(lines);
  }
}

/// La cita de Camila con Marta, hoy miércoles de 10:00 a 10:45.
final camilaAtTen = AppointmentToMove(
  appointmentId: 'cita-camila',
  clientName: 'Camila Paredes Ríos',
  day: wednesday,
  startMinute: 10 * 60,
  endMinute: 10 * 60 + 45,
  notes: 'Trae su esmalte',
  lines: const [
    MoveLine(
      lineId: 'linea-1',
      serviceId: 'manicure',
      serviceName: 'Manicure semipermanente',
      professionalId: 'marta',
      professionalName: 'Marta Díaz',
    ),
  ],
);
