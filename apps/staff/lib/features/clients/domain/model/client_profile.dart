import 'client_tag.dart';

/// Los datos de la ficha de una clienta.
class ClientProfile {
  const ClientProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.fullRegistration,
    required this.since,
    required this.tags,
    this.email,
    this.documentType,
    this.documentNumber,
    this.birthDate,
    this.internalNotes,
  });

  final String id;
  final String fullName;
  final String phone;
  final String? email;

  /// El tipo de su documento de identidad, por su código («DNI»), y su número; `null` si
  /// la ficha no lo tiene.
  final String? documentType;
  final String? documentNumber;

  /// Su documento como se lee: «DNI 45678912».
  String? get document =>
      documentNumber == null ? null : [?documentType, documentNumber].join(' ');
  final DateTime? birthDate;

  /// Lo que el personal apunta de ella para sí: no es clínico.
  final String? internalNotes;

  /// Sus etiquetas.
  final List<ClientTag> tags;

  /// Su ficha tiene documento y fecha de nacimiento, que algunos servicios exigen.
  final bool fullRegistration;

  /// Cuándo se dio de alta.
  final DateTime since;
}
