import 'agenda_appointment.dart';
import 'appointment_service.dart';

/// Quien tiene la sesión abierta, con lo que decide qué puede hacer en la agenda.
class AgendaViewer {
  const AgendaViewer({
    required this.employeeId,
    required this.frontDesk,
    required this.clinicalPermission,
    this.charges = false,
  });

  final String employeeId;

  /// Administradora o recepción: lleva la visita (llegadas, confirmaciones, cancelaciones)
  /// y puede avanzar el servicio de cualquier profesional en su nombre.
  final bool frontDesk;

  /// Puede ver el contenido de la ficha clínica: las alertas, y no solo que existen.
  final bool clinicalPermission;

  /// Tiene el permiso de cobrar las citas en las que atiende, sin llevar la caja. En quien
  /// lleva la recepción no cambia nada: ya cobra.
  final bool charges;

  /// Hace alguno de los servicios de esa cita.
  bool attendsIn(AgendaAppointment appointment) => appointment.services.any(
    (service) => service.professionalId == employeeId,
  );

  /// Marca su llegada, y la deshace: recepción, o quien atiende en ella. Sin nadie en
  /// recepción, quien atiende no podría empezar su servicio.
  bool mayReceive(AgendaAppointment appointment) =>
      frontDesk || attendsIn(appointment);

  /// La cobra: recepción, o quien atiende en ella y tiene el permiso de cobrar.
  bool mayCharge(AgendaAppointment appointment) =>
      frontDesk || (charges && attendsIn(appointment));

  /// Cada profesional lleva sus servicios; recepción puede hacerlo en su nombre.
  bool mayAdvance(AppointmentService service) =>
      frontDesk || service.professionalId == employeeId;
}
