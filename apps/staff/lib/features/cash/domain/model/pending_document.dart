import 'sale_document.dart';

/// Un comprobante que el centro tiene que emitir fuera y cuyo número aún no ha anotado.
class PendingDocument {
  const PendingDocument({
    required this.id,
    required this.saleId,
    required this.typeName,
    required this.currency,
    required this.total,
    required this.createdAt,
    required this.buyer,
  });

  final String id;

  /// La venta de la que es.
  final String saleId;

  /// Qué comprobante es: boleta, factura, nota de crédito…
  final String typeName;
  final String currency;
  final double total;

  /// Cuándo se cobró la venta, en la hora de la sede.
  final DateTime createdAt;

  /// A nombre de quién va; `null` si no se pusieron sus datos.
  final Buyer? buyer;
}
