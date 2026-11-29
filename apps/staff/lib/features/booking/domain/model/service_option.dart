/// Un servicio del catálogo que se puede reservar.
class ServiceOption {
  const ServiceOption({
    required this.id,
    required this.name,
    required this.basePrice,
    required this.currency,
    required this.hasVariants,
    required this.walkInAllowed,
    this.durationMinutes,
  });

  final String id;
  final String name;

  /// Moneda del precio, en código ISO 4217.
  final String currency;

  /// Precio de partida. El que se cobra depende de la profesional y lo fija el servidor.
  final double basePrice;

  /// `null` si la duración la ponen sus variantes.
  final int? durationMinutes;

  /// Hay que elegir una variante para reservarlo.
  final bool hasVariants;

  /// No pide ningún registro: puede recibirlo alguien de paso, sin ficha.
  final bool walkInAllowed;
}
