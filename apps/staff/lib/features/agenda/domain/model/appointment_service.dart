import 'appointment_status.dart';

/// Un servicio de una cita, como se lee en su detalle.
class AppointmentService {
  const AppointmentService({
    required this.lineId,
    required this.serviceId,
    required this.serviceName,
    required this.professionalId,
    required this.professionalName,
    required this.startMinute,
    required this.price,
    required this.status,
    required this.requiresConsent,
    this.variantId,
    this.roomName,
  });

  final String lineId;

  /// Qué se reservó y con quién: lo que hace falta para llevar la cita a otra hora sin
  /// cambiarle nada más.
  final String serviceId;
  final String? variantId;
  final String professionalId;

  /// El nombre del servicio y, si lleva variante, el de la variante detrás.
  final String serviceName;
  final String professionalName;

  /// El espacio que ocupa (cabina, sillón, consultorio); `null` si no ocupa ninguno.
  final String? roomName;

  /// Hora prevista de inicio, en minutos desde la medianoche de la sede.
  final int startMinute;

  /// Precio fijado al reservar.
  final double price;
  final LineStatus status;

  /// No empieza sin su consentimiento firmado en esta cita, y solo lo inicia su
  /// profesional, con su PIN.
  final bool requiresConsent;

  /// El mismo servicio en otro estado.
  AppointmentService withStatus(LineStatus status) => AppointmentService(
    lineId: lineId,
    serviceId: serviceId,
    variantId: variantId,
    serviceName: serviceName,
    professionalId: professionalId,
    professionalName: professionalName,
    roomName: roomName,
    startMinute: startMinute,
    price: price,
    status: status,
    requiresConsent: requiresConsent,
  );

  /// Ya está hecho o no se va a hacer: no queda nada que avanzar en él.
  bool get resolved =>
      status == LineStatus.completed || status == LineStatus.notPerformed;
}
