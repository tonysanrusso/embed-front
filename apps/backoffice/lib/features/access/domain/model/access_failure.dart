/// Por qué no se ha podido entrar en el panel.
enum AccessFailureReason {
  /// No se ha completado la identificación en el gestor de identidades.
  identityFailed,

  /// La cuenta con la que se ha identificado no es de nadie del equipo de la plataforma.
  notPanelUser,

  /// No se ha llegado al servidor.
  unreachable,

  unexpected,
}

class AccessFailure implements Exception {
  const AccessFailure(this.reason);

  final AccessFailureReason reason;

  @override
  String toString() => 'AccessFailure(${reason.name})';
}
