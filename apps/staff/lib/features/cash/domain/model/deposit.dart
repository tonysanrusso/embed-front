/// Qué ha sido del adelanto de una cita.
enum DepositState {
  /// Cobrado y a la espera: de la cita o, si se canceló a tiempo, de que se decida.
  held,

  /// Descontado de la venta de la cita.
  applied,

  /// Devuelto en dinero.
  refunded,

  /// Retenido como penalidad, según las reglas del centro.
  retained,

  /// Convertido en saldo a favor de la clienta.
  credited,
}

/// El adelanto que una clienta pagó por una cita.
class Deposit {
  const Deposit({
    required this.id,
    required this.amount,
    required this.currency,
    required this.state,
  });

  final String id;
  final double amount;
  final String currency;
  final DepositState state;
}
