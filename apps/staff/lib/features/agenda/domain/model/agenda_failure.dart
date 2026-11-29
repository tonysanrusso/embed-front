/// Motivo por el que no se ha podido consultar la agenda o cambiar una cita.
enum AgendaFailureReason {
  /// Sin conexión con el servidor.
  unreachable,

  /// La cita ya no está como se veía: otra tablet la ha cambiado y la acción no vale.
  outdated,

  /// La clienta tiene alertas que nadie ha confirmado todavía: el servicio no empieza.
  alertsPending,

  /// El PIN con el que la profesional confirma el inicio no es el suyo.
  wrongPin,

  /// Demasiados intentos con el PIN: queda bloqueado unos minutos.
  pinLocked,

  /// La clienta no autoriza fotos de sus sesiones: no se guarda ninguna.
  photosNotAuthorized,

  /// La clienta es menor de edad: falta decir quién firma con ella.
  guardianRequired,

  /// El centro está suspendido y la app es solo de consulta.
  centerSuspended,

  /// Cualquier otro fallo.
  unexpected,
}

class AgendaFailure implements Exception {
  const AgendaFailure(this.reason);

  final AgendaFailureReason reason;

  @override
  String toString() => 'AgendaFailure(${reason.name})';
}
