import 'dart:math';

/// Lo que al centro le cuesta cobrar con un método de pago: lo que su proveedor (el de la
/// tarjeta, Yape, Plin) se queda de cada cobro. Es un gasto del centro: la clienta paga lo
/// mismo.
class MethodFee {
  const MethodFee({required this.percent, this.fixed = 0});

  static const none = MethodFee(percent: 0);

  /// Lo más que puede ser el porcentaje: por encima es un número mal escrito.
  static const maxPercent = 30.0;

  /// Tanto por ciento de lo cobrado, con sus impuestos.
  final double percent;

  /// Parte fija por cada cobro, en la moneda del centro.
  final double fixed;

  bool get isNone => percent == 0 && fixed == 0;

  /// La comisión de un cobro de ese importe: nunca más que lo cobrado.
  double of(double amount) =>
      min(amount, (amount * percent).round() / 100 + fixed);

  @override
  bool operator ==(Object other) =>
      other is MethodFee && other.percent == percent && other.fixed == fixed;

  @override
  int get hashCode => Object.hash(percent, fixed);
}

/// Un método de pago del país del centro, y si el centro lo acepta.
class AcceptedMethod {
  const AcceptedMethod({
    required this.id,
    required this.name,
    required this.enabled,
    required this.cash,
    this.fee = MethodFee.none,
  });

  final String id;
  final String name;
  final bool enabled;

  /// Es el efectivo: no pasa por ningún proveedor, así que no tiene comisión.
  final bool cash;

  /// Lo que hoy cuesta cobrar con él.
  final MethodFee fee;
}

extension AcceptedMethods on List<AcceptedMethod> {
  /// Ese método no se puede apagar: es el único con el que el centro cobra.
  bool isLastEnabled(AcceptedMethod method) =>
      method.enabled && where((other) => other.enabled).length == 1;
}
