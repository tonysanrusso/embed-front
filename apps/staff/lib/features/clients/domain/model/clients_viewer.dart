/// Quien tiene la sesión abierta, con lo que decide qué ve de una clienta.
class ClientsViewer {
  const ClientsViewer({
    required this.frontDesk,
    required this.admin,
    required this.clinicalPermission,
    required this.clinicalRecord,
    required this.clinicalPhotos,
    required this.currency,
  });

  /// La moneda del centro, por su código, para leer los importes.
  final String currency;

  /// Administradora o recepción: da de alta clientas y rectifica sus datos.
  final bool frontDesk;

  /// Administradora: devuelve en dinero el saldo a favor.
  final bool admin;

  /// Puede leer el contenido de la ficha clínica: qué dicen las alertas, y no solo que
  /// existen. Leerlo queda registrado como acceso a la ficha.
  final bool clinicalPermission;

  /// El centro tiene ficha clínica. Sin ella no hay alertas, ficha ni fotos que enseñar,
  /// tenga quien mira el permiso que tenga.
  final bool clinicalRecord;

  /// El centro hace fotos clínicas.
  final bool clinicalPhotos;

  /// Puede abrir la ficha clínica: el centro la tiene y a esta persona se le ha dado permiso.
  bool get readsClinicalRecord => clinicalRecord && clinicalPermission;

  /// Puede ver lo que ha firmado: con el permiso basta, lleve o no el centro ficha clínica.
  bool get readsDocuments => clinicalPermission;
}
