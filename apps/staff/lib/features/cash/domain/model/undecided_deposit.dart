/// El adelanto de una cita que ya no va a ocurrir y del que aún no se ha decidido nada:
/// sigue cobrado, a la espera de que se devuelva o pase a saldo a favor.
class UndecidedDeposit {
  const UndecidedDeposit({
    required this.appointmentId,
    required this.clientName,
    required this.appointmentAt,
    required this.amount,
    required this.currency,
  });

  final String appointmentId;
  final String clientName;

  /// Cuándo era la cita, en la hora de la sede.
  final DateTime appointmentAt;

  final double amount;
  final String currency;
}
