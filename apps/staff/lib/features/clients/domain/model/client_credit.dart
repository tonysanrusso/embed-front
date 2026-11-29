/// De dónde viene, o a dónde va, un movimiento del saldo a favor.
enum CreditOrigin {
  /// Un adelanto que pasó a saldo.
  deposit,

  /// Un servicio cobrado que no se realizó.
  unperformedService,

  /// Una venta anulada, o parte de una venta devuelta.
  saleVoid,

  /// Usado para pagar una venta.
  saleUse,

  /// Devuelto en dinero.
  cashRefund,

  /// Caducado.
  expiry,
}

/// Un movimiento del saldo a favor de una clienta.
class CreditMovement {
  const CreditMovement({
    required this.origin,
    required this.amount,
    required this.at,
    required this.note,
  });

  final CreditOrigin origin;

  /// Positivo si entra en el saldo, negativo si sale.
  final double amount;

  /// Cuándo ocurrió, en la hora de la sede.
  final DateTime at;
  final String? note;
}

/// El saldo a favor de una clienta, con sus movimientos del más reciente al más antiguo.
class ClientCredit {
  const ClientCredit({required this.balance, required this.movements});

  final double balance;
  final List<CreditMovement> movements;
}

/// Un método con el que se puede devolver saldo en dinero.
class RefundMethod {
  const RefundMethod({required this.id, required this.name});

  final String id;
  final String name;
}
