import 'move_line.dart';

/// Una cita ya reservada que se va a cambiar: de hora, de día, de servicios o de quién
/// los hace.
class AppointmentToMove {
  const AppointmentToMove({
    required this.appointmentId,
    required this.day,
    required this.startMinute,
    required this.endMinute,
    required this.lines,
    this.clientName,
    this.notes,
  });

  final String appointmentId;

  /// `null` si es una clienta de paso.
  final String? clientName;

  /// El día en el que está ahora.
  final DateTime day;

  /// Cuándo empieza y acaba ahora, en minutos desde la medianoche de la sede.
  final int startMinute;
  final int endMinute;

  /// Sus servicios tal como están, en el orden en que se hacen.
  final List<MoveLine> lines;

  /// Su nota. Al mover la cita el servidor guarda la que se le envía: hay que devolvérsela
  /// para que no se pierda.
  final String? notes;

  /// Es exactamente donde ya está: moverla ahí no cambia nada.
  bool isAt(DateTime otherDay, int minute) =>
      otherDay == day && minute == startMinute;

  /// Con esos servicios ya no es la misma cita: se ha cambiado, quitado o añadido alguno.
  bool changedBy(List<MoveLine> wanted) {
    if (wanted.length != lines.length) {
      return true;
    }
    for (final (index, line) in lines.indexed) {
      if (!line.sameAs(wanted[index])) {
        return true;
      }
    }
    return false;
  }
}
