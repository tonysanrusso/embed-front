import 'slot_line.dart';

/// Una hora del día a la que cabe la cita entera.
class BookingSlot {
  const BookingSlot({
    required this.startMinute,
    required this.endMinute,
    required this.lines,
  });

  /// Inicio del primer servicio y fin del último, en minutos desde la medianoche de la sede.
  final int startMinute;
  final int endMinute;

  /// El hueco de cada servicio, en el orden de la cita.
  final List<SlotLine> lines;

  /// Los espacios en los que será, sin repetir y en el orden de la cita.
  List<String> get rooms => {for (final line in lines) ?line.roomName}.toList();
}
