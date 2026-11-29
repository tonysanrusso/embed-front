import 'booking_failure.dart';

/// Cómo se repite una cita: cada cuántas semanas y cuántas veces, contando la primera.
class Repeat {
  const Repeat({required this.everyWeeks, required this.occurrences});

  /// Los límites del servidor.
  static const maxWeeks = 52;
  static const minOccurrences = 2;
  static const maxOccurrences = 52;

  final int everyWeeks;
  final int occurrences;

  /// El día de la última cita de la serie, si la primera es [first].
  DateTime lastDay(DateTime first) =>
      first.add(Duration(days: 7 * everyWeeks * (occurrences - 1)));
}

/// Una de las citas de una serie: cuándo es y si se ha reservado.
class SeriesOccurrence {
  const SeriesOccurrence({
    required this.day,
    required this.startMinute,
    this.notBooked,
  });

  /// Su día en la sede, y su hora en minutos desde la medianoche.
  final DateTime day;
  final int startMinute;

  /// Por qué no cabía; `null` si se ha reservado.
  final BookingFailureReason? notBooked;
}

/// Lo que ha salido de reservar una cita que se repite.
class BookingSeries {
  const BookingSeries({
    required this.firstAppointmentId,
    required this.occurrences,
  });

  /// La primera cita reservada.
  final String firstAppointmentId;

  /// Todas las de la serie, por fecha: las reservadas y las que no cabían.
  final List<SeriesOccurrence> occurrences;

  int get booked =>
      occurrences.where((occurrence) => occurrence.notBooked == null).length;
}
