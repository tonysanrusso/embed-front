import '../domain/model/booking_catalog.dart';
import '../domain/model/booking_failure.dart';
import '../domain/model/booking_line.dart';
import '../domain/model/booking_offer.dart';
import '../domain/model/booking_series.dart';
import '../domain/model/booking_slot.dart';

const _keep = Object();

/// Lo que muestra el segundo paso de la reserva: qué se va a hacer y cuándo.
class DraftState {
  const DraftState({
    required this.day,
    this.catalog,
    this.lines = const [],
    this.offer,
    this.searching = false,
    this.slot,
    this.goneMinute,
    this.submitting = false,
    this.booked = false,
    this.waitlisted = false,
    this.repeat,
    this.series,
    this.wantedMinute,
    this.failure,
  });

  /// La hora que se tocó en la agenda para abrir la cita, en minutos desde la medianoche
  /// de la sede; `null` si se abrió con el botón o se ha pasado a otro día.
  final int? wantedMinute;

  /// Se quería una hora y, con estos servicios, la cita no cabe en ella.
  bool get wantedMissed {
    final offer = this.offer;
    return wantedMinute != null &&
        offer != null &&
        !searching &&
        goneMinute == null &&
        offer.slots.isNotEmpty &&
        offer.slotAt(wantedMinute) == null;
  }

  /// El día en el que se buscan huecos.
  final DateTime day;

  /// Servicios y profesionales del centro; `null` mientras se cargan.
  final BookingCatalog? catalog;

  /// Los servicios de la cita, en el orden en que se harán.
  final List<BookingLine> lines;

  /// Lo que costaría la cita y sus huecos en [day]; `null` sin servicios o hasta que
  /// llega la primera respuesta.
  final BookingOffer? offer;

  /// Se están buscando los huecos de la cita tal y como está ahora.
  final bool searching;

  /// La hora elegida.
  final BookingSlot? slot;

  /// La hora, en minutos desde la medianoche de la sede, que se quiso reservar y que otra
  /// tablet ocupó antes. Mientras no es `null` se proponen las más cercanas.
  final int? goneMinute;

  /// Se está reservando.
  final bool submitting;

  /// La cita ya está reservada.
  final bool booked;

  /// No cabía ese día y la clienta ha quedado apuntada en la lista de espera.
  final bool waitlisted;

  /// Cómo se repite la cita; `null` si es una sola.
  final Repeat? repeat;

  /// Lo que ha salido de reservar una cita que se repite: se enseña antes de cerrar.
  final BookingSeries? series;

  final BookingFailure? failure;

  /// Se puede pulsar «Reservar»: hay hora elegida y no hay nada en marcha.
  bool get canBook => slot != null && !searching && !submitting;

  DraftState copyWith({
    DateTime? day,
    BookingCatalog? catalog,
    List<BookingLine>? lines,
    Object? offer = _keep,
    bool? searching,
    Object? slot = _keep,
    Object? goneMinute = _keep,
    bool? submitting,
    bool? booked,
    bool? waitlisted,
    Object? repeat = _keep,
    BookingSeries? series,
    Object? wantedMinute = _keep,
    Object? failure = _keep,
  }) => DraftState(
    day: day ?? this.day,
    catalog: catalog ?? this.catalog,
    lines: lines ?? this.lines,
    offer: identical(offer, _keep) ? this.offer : offer as BookingOffer?,
    searching: searching ?? this.searching,
    slot: identical(slot, _keep) ? this.slot : slot as BookingSlot?,
    goneMinute: identical(goneMinute, _keep)
        ? this.goneMinute
        : goneMinute as int?,
    submitting: submitting ?? this.submitting,
    booked: booked ?? this.booked,
    waitlisted: waitlisted ?? this.waitlisted,
    repeat: identical(repeat, _keep) ? this.repeat : repeat as Repeat?,
    series: series ?? this.series,
    wantedMinute: identical(wantedMinute, _keep)
        ? this.wantedMinute
        : wantedMinute as int?,
    failure: identical(failure, _keep)
        ? this.failure
        : failure as BookingFailure?,
  );
}
