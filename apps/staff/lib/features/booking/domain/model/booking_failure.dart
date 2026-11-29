/// Motivo por el que no se ha podido completar un paso de la reserva.
enum BookingFailureReason {
  /// Sin conexión con el servidor.
  unreachable,

  /// La hora elegida ya no está libre: otra tablet la ha ocupado, o ha cambiado un turno
  /// o un bloqueo mientras se reservaba.
  slotGone,

  /// Algo de la cita ya no vale: un servicio que ya no se ofrece, una profesional que ya
  /// no lo hace o una ficha que ya no está en uso.
  outdated,

  /// Una atención sin cita cuya hora ya no es «ahora»: se eligió hace demasiado rato.
  walkInNoLongerNow,

  /// La cita que se quería mover ya no se puede: otra tablet la ha cancelado, o su
  /// clienta ya está siendo atendida.
  notMovable,

  /// El centro está suspendido y la app es solo de consulta.
  centerSuspended,

  /// Cualquier otro fallo.
  unexpected,
}

class BookingFailure implements Exception {
  const BookingFailure(this.reason);

  final BookingFailureReason reason;

  @override
  String toString() => 'BookingFailure(${reason.name})';
}
