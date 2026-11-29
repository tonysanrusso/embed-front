import 'appointment_service.dart';

/// Quien tiene la sesión abierta, con lo que decide qué puede hacer en la agenda.
class AgendaViewer {
  const AgendaViewer({
    required this.employeeId,
    required this.frontDesk,
    required this.clinicalPermission,
  });

  final String employeeId;

  /// Administradora o recepción: lleva la visita (llegadas, confirmaciones, cancelaciones)
  /// y puede avanzar el servicio de cualquier profesional en su nombre.
  final bool frontDesk;

  /// Puede ver el contenido de la ficha clínica: las alertas, y no solo que existen.
  final bool clinicalPermission;

  /// Cada profesional lleva sus servicios; recepción puede hacerlo en su nombre.
  bool mayAdvance(AppointmentService service) =>
      frontDesk || service.professionalId == employeeId;
}
