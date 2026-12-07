import '../model/staff_exception.dart';
import '../model/staff_schedule.dart';
import '../model/week_hours.dart';

/// Los turnos del centro y el horario de cada profesional. Las operaciones lanzan
/// `SettingsFailure`.
abstract interface class StaffScheduleGateway {
  /// Los turnos en uso.
  Future<List<WorkShift>> shifts();

  Future<void> addShift(String name, List<OpeningSlot> slots);

  /// Cambia un turno; sus horas cambian para todas las que lo tienen.
  Future<void> saveShift(String id, String name, List<OpeningSlot> slots);

  /// Quita un turno. No se puede mientras esté en el horario de alguien.
  Future<void> removeShift(String id);

  Future<StaffSchedule> schedule(String employeeId);

  /// El cuadrante de una semana, contada desde la de hoy: 0, esta; 1, la que viene; -1,
  /// la pasada.
  Future<Roster> roster(int weeksAhead);

  /// Le pone un horario desde un día. El que tenía se conserva hasta la víspera.
  Future<void> assign(String employeeId, StaffPattern pattern);

  /// Las ausencias y los cambios que le quedan por delante, a un año vista.
  Future<StaffExceptions> exceptions(String employeeId);

  Future<void> addException(String employeeId, StaffExceptionData data);

  Future<void> removeException(String id);
}
