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
  cancelled,
  noShow,
}

/// Un servicio de una cita, con el nombre que tiene hoy en el catálogo.
class VisitService {
  const VisitService({
    required this.name,
    required this.professionalName,
    this.performed = true,
  });

  final String name;
  final String professionalName;

  /// Si no, se marcó como no realizado.
  final bool performed;
}

/// Una cita de la ficha.
class ClientVisit {
  const ClientVisit({
    required this.appointmentId,
    required this.startsAt,
    required this.state,
    required this.total,
    required this.services,
  });

  final String appointmentId;

  /// Cuándo empieza, en la hora de la sede.
  final DateTime startsAt;
  final VisitState state;
  final double total;
  final List<VisitService> services;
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
