/// El hueco de un servicio dentro de una hora a la que cabe la cita.
class SlotLine {
  const SlotLine({
    required this.startsAt,
    required this.startMinute,
    required this.endMinute,
    this.roomId,
    this.roomName,
  });

  /// El instante exacto de inicio, que es lo que se reserva.
  final DateTime startsAt;

  /// Inicio y fin en minutos desde la medianoche de la sede, para mostrarlos.
  final int startMinute;
  final int endMinute;

  /// Cabina libre que el servidor propone; `null` si el servicio no usa cabina.
  final String? roomId;

  /// Cómo se llama ese espacio, para decirlo al elegir la hora.
  final String? roomName;
}
