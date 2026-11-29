import '../model/appointment_to_move.dart';
import '../model/move_line.dart';
import '../model/booking_catalog.dart';
import '../model/booking_line.dart';
import '../model/booking_offer.dart';
import '../model/booking_series.dart';
import '../model/booking_slot.dart';
import '../model/client_summary.dart';
import '../model/service_choices.dart';
import '../model/waitlist_entry.dart';

/// Lo que la reserva de una cita necesita del servidor. Todas sus operaciones fallan con
/// un `BookingFailure`.
abstract interface class BookingGateway {
  /// Clientas cuyo nombre, teléfono o documento contiene ese texto.
  Future<List<ClientSummary>> searchClients(String text);

  /// Clientas que ya tienen ese teléfono, para avisar antes de dar de alta otra.
  Future<List<ClientSummary>> findDuplicates(String phone);

  /// Da de alta una clienta con el registro básico.
  Future<ClientSummary> registerClient({
    required String fullName,
    required String phone,
  });

  Future<BookingCatalog> loadCatalog();

  Future<ServiceChoices> serviceChoices(String serviceId);

  /// Lo que costaría la cita y las horas de ese día a las que cabe. No reserva nada.
  /// [clientId] es `null` para alguien de paso. Con [fromNow], que es para atender sin
  /// cita, se prueba además este mismo minuto, y la oferta dice si cabe.
  Future<BookingOffer> findSlots({
    required DateTime day,
    required String? clientId,
    required List<BookingLine> lines,
    required bool fromNow,
  });

  /// Reserva la cita en esa hora, con la cabina que el servidor propuso para cada
  /// servicio, y devuelve el identificador de la cita.
  Future<String> book({
    required String clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    String? notes,
  });

  /// Atiende sin cita a quien ya está en el centro: crea la cita en esa hora de hoy, ya
  /// llegada, y devuelve su identificador. [clientId] es `null` para alguien de paso.
  Future<String> attendNow({
    required String? clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    String? notes,
  });

  /// Reserva la cita en esa hora y la repite como dice [repeat]. Cada una se comprueba
  /// por separado: las que no caben no se reservan y vuelven con su motivo.
  Future<BookingSeries> bookSeries({
    required String clientId,
    required List<BookingLine> lines,
    required BookingSlot slot,
    required Repeat repeat,
    String? notes,
  });

  /// Las horas de ese día a las que cabe una cita ya reservada, con esos servicios, y lo
  /// que costaría así. El hueco que ocupa hoy cuenta como libre, y un servicio que sigue
  /// igual conserva su precio.
  Future<BookingOffer> findMoveSlots({
    required DateTime day,
    required AppointmentToMove appointment,
    required List<MoveLine> lines,
  });

  /// Deja la cita con esos servicios y en esa hora. Los que conserva siguen como estaban;
  /// los que faltan se quitan.
  Future<void> move({
    required AppointmentToMove appointment,
    required List<MoveLine> lines,
    required BookingSlot slot,
  });

  /// El enlace que abre WhatsApp con el aviso, ya escrito, de cómo ha quedado una cita que
  /// se acaba de cambiar. Nada se envía hasta que se abre.
  Future<Uri> rescheduleNotice(String appointmentId);

  /// Apunta a la clienta en la lista de espera para ese servicio con esa profesional,
  /// entre esos dos días.
  Future<void> addToWaitlist({
    required String clientId,
    required BookingLine line,
    required DateTime from,
    required DateTime to,
    String? notes,
  });

  /// Quienes esperan un hueco, la que lleva más tiempo primero.
  Future<List<WaitlistEntry>> waitlist();

  /// Los identificadores de quienes, en la lista de espera, encajan en un hueco que se
  /// ha liberado ese día: esperan uno de esos servicios, les vale ese día y lo quieren
  /// con esa profesional o con cualquiera. [professionalByService] dice quién hacía cada
  /// servicio de la cita que ha dejado el hueco.
  Future<Set<String>> waitlistFitting({
    required DateTime day,
    required Map<String, String> professionalByService,
  });

  /// La clienta ya no espera: sale de la lista.
  Future<void> stopWaiting(String entryId);

  /// A quien esperaba se le ha reservado esa cita: sale de la lista, enlazada con ella.
  Future<void> markWaitlistBooked(String entryId, String appointmentId);
}
