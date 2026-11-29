/// Quien entra a administrar un centro: con qué correo, si ya ha aceptado la invitación y
/// cuándo entró por última vez.
class CenterAdministrator {
  const CenterAdministrator({
    required this.employeeId,
    required this.fullName,
    required this.loginEmail,
    required this.active,
    required this.invitationPending,
    this.lastLoginAt,
  });

  final String employeeId;
  final String fullName;

  /// El correo con el que entra. No tiene por qué ser el de contacto del centro.
  final String loginEmail;

  /// En activo en el centro. Con la ficha desactivada conserva su acceso, pero no entra.
  final bool active;

  /// Todavía no ha entrado con este correo: es lo único en que se le reenvía la invitación.
  /// Vuelve a estarlo al cambiarle el correo, porque le llega otra.
  final bool invitationPending;

  /// La última vez que entró, con su correo o con su PIN, en la hora de quien mira el
  /// panel; `null` si todavía no ha entrado nunca.
  final DateTime? lastLoginAt;
}
