/// Una etiqueta de las que el centro pone a sus clientas: «Piel sensible», «VIP».
class ClientTag {
  const ClientTag({
    required this.id,
    required this.name,
    this.color,
    this.active = true,
  });

  final String id;
  final String name;

  /// Su color, opaco, como `0xFFRRGGBB`; `null` si no tiene.
  final int? color;

  /// El centro la sigue ofreciendo. Si no, ya no se pone a nadie más, pero quien la tiene
  /// la conserva.
  final bool active;
}
