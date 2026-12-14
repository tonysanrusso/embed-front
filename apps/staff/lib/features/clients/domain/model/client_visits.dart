/// En qué está una cita, como le importa a quien mira la ficha.
enum VisitState {
  /// Reservada, pero el hueco se guarda solo hasta que pague el adelanto.
  awaitingDeposit,
  reserved,

  /// Ha llegado, o se le está atendiendo.
  inCenter,

  /// Vino y se le atendió.
  attended,

  /// Vino, pero no se le hizo nada: no cuenta como visita atendida.
  notPerformed,

  /// La canceló la clienta.
  cancelled,

  /// La canceló el centro: se registró por error o no podía atenderla.
  cancelledByCenter,
  noShow;

  /// No ocurrió: ni se le atendió ni sigue en pie.
  bool get gone =>
      this == notPerformed ||
      this == cancelled ||
      this == cancelledByCenter ||
      this == noShow;
}

/// Un servicio de una cita, con el nombre que tiene hoy en el catálogo.
class VisitService {
  const VisitService({
    required this.lineId,
    required this.name,
    required this.professionalName,
    this.performed = true,
    this.notPerformedReason,
    this.coveringConsent,
  });

  /// El consentimiento firmado otro día que seguía vigente cuando llegó: por él, en esta
  /// cita no firmó. `null` si no hubo.
  final ({String documentId, DateTime signedOn})? coveringConsent;

  /// El servicio dentro de la cita: con él van su nota, su consentimiento, sus fotos y
  /// sus respuestas.
  final String lineId;
  final String name;
  final String professionalName;

  /// Si no, se marcó como no realizado.
  final bool performed;

  /// Por qué no se realizó, como se escribió entonces; `null` si se hizo.
  final String? notPerformedReason;
}

/// Una cita de la ficha.
class ClientVisit {
  const ClientVisit({
    required this.appointmentId,
    required this.startsAt,
    required this.state,
    required this.total,
    required this.services,
    this.ahead = false,
    this.cancellationReason,
    this.closedByName,
    this.closedAt,
  });

  final String appointmentId;

  /// Sigue en pie y no ha acabado: está por delante. Si no, es de su historial.
  final bool ahead;

  /// Cuándo empieza, en la hora de la sede.
  final DateTime startsAt;
  final VisitState state;
  final double total;
  final List<VisitService> services;

  /// El motivo con el que se canceló, si se escribió alguno.
  final String? cancellationReason;

  /// Quién apuntó que no se iba a hacer (la canceló, marcó que no se presentó o que no
  /// se le hizo nada) y cuándo, en la hora de la sede; `null` si la cita ocurrió o sigue
  /// en pie.
  final String? closedByName;
  final DateTime? closedAt;

  /// Por qué no se hizo, cuando hay un solo porqué para toda la cita: el de su
  /// cancelación o, si vino y no se le hizo nada, el de sus servicios cuando todos dicen
  /// lo mismo. Si cada servicio tiene el suyo, se lee en cada uno.
  String? get reason {
    if (state != VisitState.notPerformed) {
      return cancellationReason;
    }
    final reasons = {
      for (final service in services) service.notPerformedReason,
    };
    return reasons.length == 1 ? reasons.single : null;
  }
}

/// Las citas de una ficha: lo que tiene por delante, su historial y las veces que ha
/// venido.
class ClientVisits {
  const ClientVisits({
    this.upcoming = const [],
    this.history = const [],
    this.historyTotal = 0,
    this.completed = 0,
    this.lastCompletedOn,
  });

  /// Las que siguen en pie y no han acabado, la más cercana primero.
  final List<ClientVisit> upcoming;

  /// Las demás, de la más reciente a la más antigua: hasta donde se hayan pedido.
  final List<ClientVisit> history;

  /// Cuántas hay en el historial, se hayan traído o no.
  final int historyTotal;

  /// Las veces que ha venido y se le ha atendido, y cuándo fue la última, en la hora de
  /// la sede.
  final int completed;
  final DateTime? lastCompletedOn;

  /// Queda historial por traer.
  bool get hasMore => history.length < historyTotal;
}

/// Un cobro de una cita, como lo enseña su detalle: la venta de la cita o su adelanto.
class VisitSale {
  const VisitSale({
    required this.number,
    required this.deposit,
    required this.voided,
    required this.total,
    required this.paymentMethods,
    required this.soldByName,
    this.documentName,
  });

  /// Su número de ticket.
  final int number;

  /// Es el cobro del adelanto, no el de la cita.
  final bool deposit;

  /// Se cobró y después se anuló.
  final bool voided;
  final double total;

  /// Con qué se pagó, sin repetir.
  final List<String> paymentMethods;

  /// Quién lo cobró.
  final String soldByName;

  /// El comprobante que se pidió: «Boleta de venta»; `null` si no tiene. Se emite fuera
  /// de la app.
  final String? documentName;
}
