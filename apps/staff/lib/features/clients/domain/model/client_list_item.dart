/// Una clienta en el resultado de una búsqueda.
class ClientListItem {
  const ClientListItem({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.fullRegistration,
    this.document,
    this.tags = const [],
    this.lastVisit,
    this.nextAppointment,
  });

  /// Sus etiquetas («VIP», «Sensible al dolor»), por nombre: cómo se llama cada una y su
  /// color, opaco, como `0xFFRRGGBB`, o `null` si no tiene.
  final List<({String name, int? color})> tags;

  final String id;
  final String fullName;
  final String phone;

  /// El número de su documento de identidad; `null` si su ficha no lo tiene.
  final String? document;

  /// Su ficha tiene documento y fecha de nacimiento, que algunos servicios exigen.
  final bool fullRegistration;

  /// Cuándo empezó la última vez que se la atendió, en la hora de la sede; `null` si nunca.
  final DateTime? lastVisit;

  /// Cuándo empieza su próxima cita, en la hora de la sede; `null` si no tiene.
  final DateTime? nextAppointment;
}
