import 'sale_origin.dart';

/// Una venta cobrada en una caja, sin su detalle, con lo que hace falta para distinguirla
/// de otra de la misma clienta: su número, qué se vendió, de qué cita y cómo se pagó.
class SoldSale {
  const SoldSale({
    required this.id,
    required this.number,
    required this.kind,
    required this.voided,
    required this.soldAt,
    required this.clientName,
    required this.currency,
    required this.total,
    required this.items,
    required this.paymentMethods,
    required this.soldByName,
    this.appointmentAt,
    this.walkIn = false,
  });

  final String id;

  /// Su número de ticket, correlativo en el centro.
  final int number;
  final SaleKind kind;

  /// Se cobró y después se anuló.
  final bool voided;

  /// Cuándo se cobró, en la hora de la sede.
  final DateTime soldAt;

  /// De quién es; `null` en una venta de paso, sin ficha.
  final String? clientName;
  final String currency;
  final double total;

  /// Lo que se vendió, en el orden de la venta.
  final List<String> items;

  /// Con qué se pagó, sin repetir.
  final List<String> paymentMethods;

  /// Quién la cobró.
  final String soldByName;

  /// Cuándo es la cita que se cobra, o la del adelanto, en la hora de la sede; `null` en
  /// una venta rápida.
  final DateTime? appointmentAt;

  /// La cita es una atención sin cita.
  final bool walkIn;
}
