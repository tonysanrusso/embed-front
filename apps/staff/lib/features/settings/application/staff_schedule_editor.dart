import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/staff_exception.dart';
import '../domain/model/staff_schedule.dart';
import '../domain/model/week_hours.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final staffScheduleEditorProvider = Provider<StaffScheduleEditor>(
  StaffScheduleEditor.new,
);

/// Cambia los turnos del centro y el horario de cada profesional. Las operaciones lanzan
/// `SettingsFailure`. Las que mueven horas devuelven a cuántas citas ya reservadas han
/// dejado fuera: el servidor no las cancela, así que hay que decirlo.
class StaffScheduleEditor {
  const StaffScheduleEditor(this._ref);

  final Ref _ref;

  Future<void> addShift(String name, List<OpeningSlot> slots) async {
    await _ref.read(staffScheduleGatewayProvider).addShift(name, slots);
    _refresh();
  }

  /// Cambia un turno, y con él el horario de todas las que lo tienen.
  Future<int> saveShift(String id, String name, List<OpeningSlot> slots) async {
    await _ref.read(staffScheduleGatewayProvider).saveShift(id, name, slots);
    _refresh();
    return _ref.read(scheduleGatewayProvider).affectedAppointments();
  }

  Future<void> removeShift(String id) async {
    await _ref.read(staffScheduleGatewayProvider).removeShift(id);
    _refresh();
  }

  /// Le pone un horario a una profesional desde un día. Las citas que pueden quedar fuera
  /// son las de las dos semanas que siguen a ese día, no las de hoy: si el horario empieza
  /// el mes que viene, las de esta semana no cambian.
  Future<int> assign(String employeeId, StaffPattern pattern) async {
    await _ref.read(staffScheduleGatewayProvider).assign(employeeId, pattern);
    _ref.invalidate(staffScheduleProvider(employeeId));
    final from = pattern.from;
    return _ref
        .read(scheduleGatewayProvider)
        .affectedAppointmentsBetween(
          from,
          DateTime(from.year, from.month, from.day + 13),
        );
  }

  /// Apunta una ausencia o un cambio de una profesional.
  Future<int> addException(String employeeId, StaffExceptionData data) async {
    await _ref
        .read(staffScheduleGatewayProvider)
        .addException(employeeId, data);
    _ref.invalidate(staffExceptionsProvider(employeeId));
    return _ref
        .read(scheduleGatewayProvider)
        .affectedAppointmentsBetween(data.from, data.to);
  }

  /// Quita una ausencia o un cambio: esos días vuelve a seguir su horario.
  Future<void> removeException(String employeeId, String id) async {
    await _ref.read(staffScheduleGatewayProvider).removeException(id);
    _ref.invalidate(staffExceptionsProvider(employeeId));
  }

  // Los turnos salen también en el horario de cada profesional.
  void _refresh() => _ref
    ..invalidate(workShiftsProvider)
    ..invalidate(staffScheduleProvider);
}
