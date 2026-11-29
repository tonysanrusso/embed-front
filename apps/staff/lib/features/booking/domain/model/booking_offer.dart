import 'client_booking.dart';
import 'closed_day.dart';
import 'booking_slot.dart';
import 'line_quote.dart';

/// Lo que costaría la cita que se está preparando y las horas de un día a las que cabe.
class BookingOffer {
  const BookingOffer({
    required this.currency,
    required this.total,
    required this.deposit,
    required this.depositHoldHours,
    required this.walkInMaxWaitMinutes,
    required this.quotes,
    required this.slots,
    this.startsNow = false,
    this.closed,
    this.clientBookings = const [],
  });

  final String currency;
  final double total;

  /// Adelanto que la cita pedirá al reservarla; cero si no pide.
  final double deposit;

  /// Horas que el centro guarda el hueco a la espera del adelanto.
  final int depositHoldHours;

  /// Precio y duración de cada servicio, en el orden de la cita.
  final List<LineQuote> quotes;

  /// Vacía si ese día la cita no cabe a ninguna hora.
  final List<BookingSlot> slots;

  /// El centro no abre ese día, y por eso no hay horas; `null` si abre.
  final ClosedDay? closed;

  /// Al atender sin cita: cabe empezando en este mismo minuto, y esa es la primera hora
  /// de [slots]. Si no, habría que esperar a la primera que haya.
  final bool startsNow;

  /// Al atender sin cita: lo que se puede esperar como mucho. [slots] no trae horas más
  /// tarde; para después se le da cita.
  final int walkInMaxWaitMinutes;

  /// Las otras citas que la clienta ya tiene ese día. Una hora que se cruce con alguna no se
  /// impide (dos servicios a la vez, con dos personas), pero se avisa: puede ser un error.
  final List<ClientBooking> clientBookings;

  bool get asksDeposit => deposit > 0;

  /// Las citas suyas con las que se cruza esa hora.
  List<ClientBooking> clashesWith(BookingSlot slot) => [
    for (final booking in clientBookings)
      if (booking.startMinute < slot.endMinute &&
          booking.endMinute > slot.startMinute)
        booking,
  ];

  /// El hueco que empieza justo a esa hora; `null` si la cita no cabe ahí, o si no se
  /// quería ninguna.
  BookingSlot? slotAt(int? minute) =>
      slots.where((slot) => slot.startMinute == minute).firstOrNull;

  /// Las horas más cercanas a la que se quería, de la más cercana a la más lejana.
  List<BookingSlot> nearestTo(int minute, {required int count}) {
    final byDistance = [...slots]
      ..sort(
        (a, b) => (a.startMinute - minute).abs().compareTo(
          (b.startMinute - minute).abs(),
        ),
      );
    return byDistance.take(count).toList();
  }
}
