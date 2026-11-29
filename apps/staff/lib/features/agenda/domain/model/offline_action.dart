/// Lo que se puede apuntar sin conexión.
enum OfflineActionKind {
  /// La clienta ha llegado.
  arrived,

  /// Ha empezado un servicio.
  lineStarted,

  /// Ha acabado un servicio.
  lineFinished,
}

/// Algo que se ha hecho en la tablet mientras no había conexión, y que espera a enviarse.
class OfflineAction {
  const OfflineAction({
    required this.id,
    required this.kind,
    required this.appointmentId,
    required this.at,
    required this.about,
    this.lineId,
    this.pin,
    this.alertsAcknowledged = false,
  });

  /// Lo identifica: si se envía dos veces, el servidor no lo aplica dos veces.
  final String id;
  final OfflineActionKind kind;
  final String appointmentId;

  /// El servicio; `null` al marcar la llegada.
  final String? lineId;

  /// Cuándo ocurrió de verdad, según la tablet.
  final DateTime at;

  /// De quién era y qué: lo que se dice al avisar de que no se pudo aplicar.
  final String about;

  /// El PIN de la profesional, tecleado sin conexión para iniciar un servicio con
  /// consentimiento: se comprueba al enviar.
  final String? pin;

  /// Quien lo inició confirmó que las alertas se habían tenido en cuenta.
  final bool alertsAcknowledged;
}

/// Lo que pasó con algo apuntado sin conexión al enviarlo.
class OfflineOutcome {
  const OfflineOutcome({required this.action, required this.applied, this.why});

  final OfflineAction action;

  /// Se aplicó, o ya estaba hecho desde otra tablet.
  final bool applied;

  /// Por qué no se pudo aplicar, como lo dice el servidor.
  final String? why;
}
