/// Por qué no ha salido algo del equipo del panel.
enum PanelTeamFailureReason {
  /// No se ha llegado al servidor.
  unreachable,

  /// Ya hay alguien del equipo con ese correo.
  emailTaken,

  /// Ya ha entrado alguna vez, o no tiene acceso: no hay invitación que reenviar.
  notPending,

  /// Nadie se quita el acceso a sí mismo.
  self,

  /// Esa persona ya no está en el equipo.
  gone,

  /// El servidor no acepta esos datos.
  invalid,

  /// Quien tiene la sesión no lleva el equipo.
  forbidden,
  unexpected,
}

class PanelTeamFailure implements Exception {
  const PanelTeamFailure(this.reason);

  final PanelTeamFailureReason reason;

  @override
  String toString() => 'PanelTeamFailure(${reason.name})';
}
