/// Un pago de una venta con un método.
class Payment {
  const Payment({
    required this.methodId,
    required this.amount,
    this.cashReceived,
    this.operationNumber,
  });

  final String methodId;

  /// Lo que se cobra con este método.
  final double amount;

  /// En efectivo, lo que entrega la clienta: con ello el servidor calcula el vuelto.
  final double? cashReceived;

  /// El número de la operación, si se apunta.
  final String? operationNumber;
}
