/// La nota de sesión de un servicio de un día anterior que su profesional dejó sin escribir.
class EarlierNote {
  const EarlierNote({
    required this.appointmentId,
    required this.lineId,
    required this.day,
    required this.serviceName,
    this.clientName,
  });

  final String appointmentId;

  /// El servicio de la cita al que le falta la nota.
  final String lineId;

  /// El día de la cita en la sede.
  final DateTime day;

  final String serviceName;

  /// `null` si la cita era de alguien de paso.
  final String? clientName;
}
