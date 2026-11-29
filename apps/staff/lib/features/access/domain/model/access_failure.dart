/// Motivo por el que no se ha podido completar una acción de acceso.
enum AccessFailureReason {
  /// PIN incorrecto, o la persona no puede entrar.
  wrongPin,

  /// Demasiados PIN fallidos: bloqueada unos minutos en este dispositivo.
  pinLocked,

  /// La cuenta con la que se ha identificado no es la de una administradora activa.
  notAnAdministrator,

  /// No se ha podido completar la identificación en el gestor de identidades.
  identityFailed,

  /// Al cambiar el PIN, el actual no es el suyo.
  currentPinWrong,

  /// Al cambiar el PIN, el nuevo ya lo usa otra persona del centro.
  pinInUse,

  /// El centro está suspendido y no admite cambios.
  centerSuspended,

  /// La sesión se ha cortado; la app ya está cambiando de pantalla por su cuenta.
  sessionCut,

  /// Sin conexión con el servidor.
  unreachable,

  /// Cualquier otro fallo.
  unexpected,
}

class AccessFailure implements Exception {
  const AccessFailure(this.reason);

  final AccessFailureReason reason;

  @override
  String toString() => 'AccessFailure(${reason.name})';
}
