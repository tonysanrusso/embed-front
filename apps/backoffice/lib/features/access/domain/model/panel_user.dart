/// Quien tiene la sesión del panel.
class PanelUser {
  const PanelUser({
    required this.id,
    required this.fullName,
    required this.superadmin,
  });

  final String id;
  final String fullName;

  /// Puede todo. Si no, es de soporte: ve lo mismo, pero no cambia el estado ni los
  /// módulos de un centro, ni el acceso de quien lo administra, ni la versión mínima de
  /// la app, ni lleva el equipo del panel.
  final bool superadmin;
}
