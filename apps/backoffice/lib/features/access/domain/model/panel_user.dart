/// Quien tiene la sesión del panel.
class PanelUser {
  const PanelUser({required this.fullName, required this.superadmin});

  final String fullName;

  /// Puede todo. Si no, es de soporte: todo salvo cambiar el estado o los módulos de un
  /// centro.
  final bool superadmin;
}
