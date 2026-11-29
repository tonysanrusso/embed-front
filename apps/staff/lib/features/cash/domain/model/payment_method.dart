/// Un método de pago de los que el centro acepta.
class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.name,
    required this.cash,
    required this.takesOperationNumber,
  });

  final String id;
  final String name;

  /// Es efectivo: se apunta lo que entrega la clienta y se le da el vuelto.
  final bool cash;

  /// Admite apuntar el número de la operación (Yape, Plin, tarjeta, transferencia).
  final bool takesOperationNumber;
}
