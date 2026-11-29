/// Qué se le pide autorizar a una clienta.
enum AuthorizationKind {
  /// La política de privacidad del centro.
  privacy,

  /// Las fotos de sus sesiones, para su ficha.
  photos,

  /// Recibir novedades y ofertas.
  marketing,

  /// Que el centro publique sus fotos.
  publicity,
}

/// La madre, el padre o el tutor que responde con una clienta menor de edad.
typedef AuthorizationGuardian = ({String name, String document});

/// Lo que una clienta ha respondido a una autorización.
class ClientAuthorization {
  const ClientAuthorization({
    required this.kind,
    required this.accepted,
    this.decidedAt,
    this.published = true,
    this.guardianRequired = false,
  });

  /// Es menor de edad: lo que responda lo firma también su madre, su padre o su tutor.
  final bool guardianRequired;

  /// El centro tiene publicado el texto de esta autorización. Sin él no hay nada que
  /// aceptar ni que apuntar.
  final bool published;

  final AuthorizationKind kind;

  /// Lo último que respondió; `null` si aún no ha respondido.
  final bool? accepted;

  /// Cuándo lo respondió.
  final DateTime? decidedAt;
}
