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
    required this.hasPin,
  });

  final String id;
  final String fullName;
  final Set<EmployeeRole> roles;

  /// Puede ver fichas clínicas, fotos y consentimientos.
  final bool clinicalPermission;

  /// Permiso expreso para que una profesional cree y mueva citas.
  final bool schedulingPermission;

  /// Ya tiene PIN. Quien administra y ha entrado con su cuenta puede no tenerlo todavía.
  final bool hasPin;

  /// La misma persona, ya con su PIN puesto.
  SessionEmployee withPin() => SessionEmployee(
    id: id,
    fullName: fullName,
    roles: roles,
    clinicalPermission: clinicalPermission,
    schedulingPermission: schedulingPermission,
    hasPin: true,
  );
}
