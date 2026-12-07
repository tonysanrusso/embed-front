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

  /// Por dónde empieza cada persona.
  ///
  /// - Quien solo atiende, por su día.
  /// - Quien no atiende (recepción o administración), por la agenda.
  /// - Quien atiende y además lleva el mostrador: por su día si es la única que atiende
  ///   en el centro ([attendsAlone]), porque entonces su día es el del centro; si hay más
  ///   profesionales, por la agenda, que es donde ve llegar a las clientas de todas.
  static AppSection startOf(
    Set<EmployeeRole> roles, {
    required bool attendsAlone,
  }) {
    if (!roles.contains(EmployeeRole.professional)) {
      return agenda;
    }
    return !_frontDesk(roles) || attendsAlone ? myDay : agenda;
  }

  /// Su inicio depende de cuántas personas atienden en el centro: hay que preguntarlo.
  static bool startDependsOnTeam(Set<EmployeeRole> roles) =>
      roles.contains(EmployeeRole.professional) && _frontDesk(roles);
}
