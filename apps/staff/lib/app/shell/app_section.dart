import '../../features/access/domain/model/employee_role.dart';

/// Una sección de la app, de las de la barra lateral.
enum AppSection {
  myDay,
  agenda,
  reminders,
  clients,
  cash,
  settings;

  /// Las secciones de una persona según sus roles, en el orden de la barra lateral.
  /// «Mi día» es de quien realiza servicios; las clientas las ve todo el personal; los
  /// recordatorios y la caja los llevan recepción y las administradoras.
  static List<AppSection> of(Set<EmployeeRole> roles) => [
    if (roles.contains(EmployeeRole.professional)) myDay,
    agenda,
    if (_frontDesk(roles)) reminders,
    clients,
    if (_frontDesk(roles)) cash,
    settings,
  ];

  static bool _frontDesk(Set<EmployeeRole> roles) =>
      roles.contains(EmployeeRole.admin) ||
      roles.contains(EmployeeRole.reception);

  /// Por dónde empieza: el inicio sale de los roles, no del tamaño del centro. Quien lleva
  /// la agenda (administradora o recepción) empieza por ella, aunque también atienda; la
  /// profesional, por su día.
  static AppSection startOf(Set<EmployeeRole> roles) {
    return roles.contains(EmployeeRole.professional) && !_frontDesk(roles)
        ? myDay
        : agenda;
  }
}
