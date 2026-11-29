import 'client_summary.dart';

/// Una clienta que espera un hueco para un servicio, entre dos días.
class WaitlistEntry {
  const WaitlistEntry({
    required this.id,
    required this.client,
    required this.serviceName,
    required this.professionalName,
    required this.from,
    required this.to,
    required this.notes,
  });

  final String id;
  final ClientSummary client;

  /// Para qué servicio espera; `null` si el centro ya no lo ofrece.
  final String? serviceName;

  /// Con quién lo quiere; `null` si le vale cualquiera.
  final String? professionalName;

  /// Entre qué días le vale, los dos incluidos.
  final DateTime from;
  final DateTime to;
  final String? notes;

  /// Ya pasó el último día que le valía: no encaja en ningún hueco, pero puede que aún
  /// quiera la cita. Se comparan días del calendario, no instantes.
  bool passedBy(DateTime today) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).isBefore(DateTime.utc(today.year, today.month, today.day));
}
