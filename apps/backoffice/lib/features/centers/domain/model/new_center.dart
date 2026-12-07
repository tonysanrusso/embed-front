import 'package:embed_shared/validation/email.dart';

/// Un país en el que opera la plataforma.
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.currency,
  });

  final String code;
  final String name;

  /// La moneda de sus centros, por su código.
  final String currency;
}

/// Lo que hace falta para dar de alta un centro. El resto lo completa el propio centro en
/// su puesta en marcha.
class NewCenter {
  const NewCenter({
    required this.tradeName,
    required this.countryCode,
    required this.ownerName,
    required this.ownerEmail,
    this.ownerPhone = '',
    this.trialEndsOn,
    this.notes = '',
  });

  final String tradeName;

  /// `null` mientras no se ha elegido.
  final String? countryCode;

  /// Quién lo lleva: será su primera administradora, y a su correo llega la invitación.
  final String ownerName;
  final String ownerEmail;
  final String ownerPhone;

  /// Cuándo acaba su prueba; `null` para la duración de siempre.
  final DateTime? trialEndsOn;

  /// Notas del panel: el centro no las ve.
  final String notes;

  /// Tiene lo que no puede faltar: nombre, país, y quién lo lleva con un correo que vale.
  bool get valid =>
      tradeName.trim().isNotEmpty &&
      countryCode != null &&
      ownerName.trim().isNotEmpty &&
      looksLikeEmail(ownerEmail);
}
