/// Un método de pago del país del centro, y si el centro lo acepta.
class AcceptedMethod {
  const AcceptedMethod({
    required this.id,
    required this.name,
    required this.enabled,
  });

  final String id;
  final String name;
  final bool enabled;
}

extension AcceptedMethods on List<AcceptedMethod> {
  /// Ese método no se puede apagar: es el único con el que el centro cobra.
  bool isLastEnabled(AcceptedMethod method) =>
      method.enabled && where((other) => other.enabled).length == 1;
}
