/// Cómo ha quedado una devolución de parte de una venta: lo que vuelve en dinero y lo que
/// pasa a saldo a favor de la clienta. Lo reparte el servidor: lo que se pagó con saldo o
/// con adelanto vuelve siempre como saldo.
class SaleRefund {
  const SaleRefund({
    required this.currency,
    required this.moneyRefunded,
    required this.creditAdded,
  });

  final String currency;
  final double moneyRefunded;
  final double creditAdded;
}
