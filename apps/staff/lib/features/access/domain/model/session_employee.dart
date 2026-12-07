import 'employee_role.dart';

/// La persona que tiene la sesión abierta, con lo que la app necesita para decidir qué
/// mostrarle.
class SessionEmployee {
  const SessionEmployee({
    required this.id,
    required this.fullName,
    required this.roles,
    required this.clinicalPermission,
    required this.schedulingPermission,
    required this.chargingPermission,
    required this.hasPin,
  });

  final String id;
  final String fullName;
  final Set<EmployeeRole> roles;

  /// Puede ver fichas clínicas, fotos y consentimientos.
  final bool clinicalPermission;

  /// Permiso expreso para que una profesional cree y mueva citas.
  final bool schedulingPermission;

  /// Permiso expreso para que quien atiende cobre las citas en las que trabaja, sin llevar
  /// la caja.
  final bool chargingPermission;

  /// Ya tiene PIN. Quien administra y ha entrado con su cuenta puede no tenerlo todavía.
  final bool hasPin;

  /// La misma persona, ya con su PIN puesto.
  SessionEmployee withPin() => SessionEmployee(
    id: id,
    fullName: fullName,
    roles: roles,
    clinicalPermission: clinicalPermission,
    schedulingPermission: schedulingPermission,
    chargingPermission: chargingPermission,
    hasPin: true,
  );
}
