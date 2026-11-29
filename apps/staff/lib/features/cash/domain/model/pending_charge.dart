/// Una cita con algo por cobrar: la clienta ya llegó y aún no ha pagado. Puede ser de hoy
/// o de un día anterior que quedó sin cobrar.
class PendingCharge {
  const PendingCharge({
    required this.appointmentId,
    required this.startsAt,
    required this.today,
    required this.total,
    required this.depositPaid,
    required this.allFinished,
    this.clientName,
  });

  final String appointmentId;

  /// `null` si es una clienta de paso.
  final String? clientName;

  /// Cuándo empieza, en la hora de la sede.
  final DateTime startsAt;

  /// Es de hoy. Las de otros días se distinguen: quedaron sin cobrar.
  final bool today;

  /// A qué hora empieza, en minutos desde la medianoche de la sede.
  int get startMinute => startsAt.hour * 60 + startsAt.minute;
  final double total;

  /// El adelanto que ya pagó.
  final double depositPaid;

  /// Todos sus servicios han terminado. Se puede cobrar antes, pero conviene saberlo.
  final bool allFinished;

  /// Lo que queda por cobrar.
  double get due => total - depositPaid;
}
