/// Por qué no ha salido algo de los recordatorios.
enum RemindersFailureReason {
  /// No se ha llegado al servidor.
  unreachable,

  /// La cita ya no está para recordar: se canceló, o la clienta ya llegó.
  appointmentGone,

  /// El centro está suspendido: se puede consultar, pero no cambiar nada.
  centerSuspended,

  /// En este dispositivo no hay con qué abrir WhatsApp.
  cannotOpen,

  unexpected,
}

class RemindersFailure implements Exception {
  const RemindersFailure(this.reason);

  final RemindersFailureReason reason;

  @override
  String toString() => 'RemindersFailure(${reason.name})';
}
