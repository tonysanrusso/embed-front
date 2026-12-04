/// Motivo por el que algo del modo clienta no se ha podido cargar o guardar.
enum ClientModeFailureReason {
  /// Sin conexión con el servidor.
  unreachable,

  /// Ese paso ya no está pendiente: se resolvió desde otra tablet o se omitió.
  alreadyResolved,

  /// A su ficha le faltan datos que lo que firma exige: se completan en recepción.
  recordIncomplete,

  /// El centro está suspendido y la app es solo de consulta.
  centerSuspended,

  /// Cualquier otro fallo.
  unexpected,
}

class ClientModeFailure implements Exception {
  const ClientModeFailure(this.reason);

  final ClientModeFailureReason reason;

  @override
  String toString() => 'ClientModeFailure(${reason.name})';
}
