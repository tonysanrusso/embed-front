/// Por qué no ha salido algo de la caja.
enum CashFailureReason {
  /// No se ha llegado al servidor.
  unreachable,

  /// La caja está cerrada: no se puede cobrar ni anotar nada.
  closed,

  /// Otra tablet ya la había abierto.
  alreadyOpen,

  /// El importe no vale: negativo, o más salida que efectivo hay.
  invalidAmount,

  /// El pago no cuadra con lo que se debe.
  invalidPayment,

  /// Al comprobante le faltan datos de quien compra, o el número de su documento no vale.
  buyerInvalid,

  /// El descuento no vale: más que el importe al que se aplica, o más del cien por cien.
  discountInvalid,

  /// El PIN con el que se quería aprobar un descuento no es de una administradora.
  approvalDenied,

  /// Ese número ya está anotado en otro comprobante del mismo tipo y serie.
  numberTaken,

  /// Falta un email válido al que enviar el ticket.
  emailMissing,

  /// La venta ya no está como se veía: otra tablet la cobró o la cambió.
  outdated,

  /// El centro está suspendido: se puede consultar, pero no cobrar.
  centerSuspended,

  unexpected,
}

class CashFailure implements Exception {
  const CashFailure(this.reason);

  final CashFailureReason reason;

  @override
  String toString() => 'CashFailure(${reason.name})';
}
