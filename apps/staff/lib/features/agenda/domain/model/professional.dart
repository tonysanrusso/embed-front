/// Una profesional del centro, con lo que la agenda necesita para ponerle nombre y color.
class Professional {
  const Professional({required this.id, required this.fullName, this.color});

  final String id;
  final String fullName;

  /// Color con el que aparece en la agenda (0xAARRGGBB); `null` si el centro no se lo ha
  /// puesto.
  final int? color;
}
