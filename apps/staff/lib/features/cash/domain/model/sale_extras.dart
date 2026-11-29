/// Algo que se elige por su nombre: una profesional, una variante de un servicio.
typedef Named = ({String id, String name});

/// Un servicio del catálogo que se puede añadir a un cobro porque se hizo en la sesión
/// sin estar reservado.
class ExtraService {
  const ExtraService({
    required this.id,
    required this.name,
    required this.price,
    required this.hasVariants,
  });

  final String id;
  final String name;

  /// Su precio de partida. El que se cobra lo fija el servidor según quién lo hizo.
  final double price;

  /// Hay que decir cuál de sus variantes se hizo.
  final bool hasVariants;
}

/// Lo que hay que decir de un servicio extra: cuál de sus variantes, y quién lo hizo.
class ExtraChoices {
  const ExtraChoices({required this.variants, required this.professionals});

  /// Vacía si el servicio no tiene variantes.
  final List<Named> variants;

  /// Quienes hacen ese servicio.
  final List<Named> professionals;
}

/// Una ficha a cuyo nombre se puede poner una venta.
class SaleClient {
  const SaleClient({required this.id, required this.name, required this.phone});

  final String id;
  final String name;
  final String phone;
}
