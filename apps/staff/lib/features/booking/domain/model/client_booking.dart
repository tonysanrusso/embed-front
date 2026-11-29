/// Una cita que la clienta ya tiene el día que se está mirando.
class ClientBooking {
  const ClientBooking({
    required this.startMinute,
    required this.endMinute,
    required this.professionalIds,
  });

  /// En minutos desde la medianoche de la sede.
  final int startMinute;
  final int endMinute;

  /// Quién la atiende, sin repetir.
  final List<String> professionalIds;
}
