import '../domain/model/booking_catalog.dart';
import '../domain/model/booking_failure.dart';
import '../domain/model/booking_offer.dart';
import '../domain/model/booking_slot.dart';
import '../domain/model/move_line.dart';

const _keep = Object();

/// Lo que muestra «Cambiar la cita»: con qué servicios queda, y a qué día y a qué hora.
class MoveState {
  const MoveState({
    required this.day,
    required this.lines,
    this.catalog,
    this.offer,
    this.searching = false,
    this.slot,
    this.goneMinute,
    this.submitting = false,
    this.moved = false,
    this.failure,
  });

  /// El día en el que se buscan horas.
  final DateTime day;

  /// Los servicios con los que queda la cita, en el orden en que se harán.
  final List<MoveLine> lines;

  /// Servicios y profesionales del centro, para cambiar un servicio o añadir otro; `null`
  /// mientras se cargan o si no se han podido cargar: entonces solo se mueve.
  final BookingCatalog? catalog;

  /// Las horas de [day] a las que cabe la cita con [lines], y lo que costaría; `null`
  /// hasta la primera respuesta.
  final BookingOffer? offer;

  /// Se están buscando las horas de [day].
  final bool searching;

  /// La hora elegida.
  final BookingSlot? slot;

  /// La hora que se quiso y que otra tablet ocupó antes. Mientras no es `null` se
  /// proponen las más cercanas.
  final int? goneMinute;

  /// Se está moviendo la cita.
  final bool submitting;

  /// La cita ya está en su nueva hora.
  final bool moved;

  final BookingFailure? failure;

  MoveState copyWith({
    DateTime? day,
    List<MoveLine>? lines,
    BookingCatalog? catalog,
    Object? offer = _keep,
    bool? searching,
    Object? slot = _keep,
    Object? goneMinute = _keep,
    bool? submitting,
    bool? moved,
    Object? failure = _keep,
  }) => MoveState(
    day: day ?? this.day,
    lines: lines ?? this.lines,
    catalog: catalog ?? this.catalog,
    offer: identical(offer, _keep) ? this.offer : offer as BookingOffer?,
    searching: searching ?? this.searching,
    slot: identical(slot, _keep) ? this.slot : slot as BookingSlot?,
    goneMinute: identical(goneMinute, _keep)
        ? this.goneMinute
        : goneMinute as int?,
    submitting: submitting ?? this.submitting,
    moved: moved ?? this.moved,
    failure: identical(failure, _keep)
        ? this.failure
        : failure as BookingFailure?,
  );
}
