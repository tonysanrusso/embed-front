/// Una clienta tal y como aparece al buscarla para darle cita.
class ClientSummary {
  const ClientSummary({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.fullRegistration,
    this.documentNumber,
    this.tags = const [],
  });

  /// Sus etiquetas («VIP», «Sensible al dolor»), por nombre: cómo se llama cada una y su
  /// color, opaco, como `0xFFRRGGBB`, o `null` si no tiene.
  final List<({String name, int? color})> tags;

  final String id;
  final String fullName;
  final String phone;
  final String? documentNumber;

  /// Tiene el registro completo (documento y fecha de nacimiento), no solo el básico.
  final bool fullRegistration;
}
