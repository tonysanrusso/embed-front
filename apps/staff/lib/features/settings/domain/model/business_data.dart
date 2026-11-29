/// Los datos del negocio. Solo el nombre comercial es obligatorio.
class BusinessData {
  const BusinessData({
    required this.tradeName,
    required this.legalName,
    required this.taxId,
    required this.taxRegimeCode,
    required this.centerTypes,
    required this.clientTerm,
  });

  final String tradeName;

  /// Razón social.
  final String? legalName;

  /// Documento del contribuyente: en Perú, el RUC.
  final String? taxId;

  /// Régimen tributario, de los del país del centro. Decide qué comprobantes da la caja.
  final String? taxRegimeCode;

  /// A qué se dedica el centro: los códigos de sus tipos, de los que la plataforma ofrece.
  /// Puede ser de varios a la vez (estética y peluquería); vacío, aún no lo ha dicho.
  final Set<String> centerTypes;

  /// Cómo llama a quien atiende: el código de uno de los términos que la plataforma
  /// ofrece. De él salen los textos de la app.
  final String clientTerm;

  /// Se pueden guardar así.
  bool get valid => tradeName.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is BusinessData &&
      other.tradeName == tradeName &&
      other.legalName == legalName &&
      other.taxId == taxId &&
      other.taxRegimeCode == taxRegimeCode &&
      other.centerTypes.length == centerTypes.length &&
      other.centerTypes.containsAll(centerTypes) &&
      other.clientTerm == clientTerm;

  @override
  int get hashCode => Object.hash(
    tradeName,
    legalName,
    taxId,
    taxRegimeCode,
    Object.hashAllUnordered(centerTypes),
    clientTerm,
  );
}

/// Un régimen tributario del país del centro.
class TaxRegime {
  const TaxRegime({required this.code, required this.name});

  final String code;
  final String name;
}

/// Un tipo de centro de los que la plataforma ofrece: estética, peluquería…
class CenterTypeOption {
  const CenterTypeOption({required this.code, required this.name});

  final String code;
  final String name;
}

/// Un término con el que el centro puede llamar a quien atiende.
class ClientTermOption {
  const ClientTermOption({required this.code, required this.plural});

  final String code;

  /// En minúsculas: «pacientes». Es lo que se enseña al elegir.
  final String plural;
}

/// Los datos del negocio y entre qué se elige al rellenarlos.
class BusinessSheet {
  const BusinessSheet({
    required this.data,
    required this.taxRegimes,
    required this.taxIdName,
    required this.taxIdDigitsOnly,
    required this.centerTypes,
    required this.clientTerms,
  });

  final BusinessData data;

  /// Los regímenes tributarios del país, en el orden en que se ofrecen.
  final List<TaxRegime> taxRegimes;

  /// Cómo se llama en el país el documento del contribuyente («RUC»), si se sabe.
  final String? taxIdName;

  /// Ese documento son solo cifras: se escribe con el teclado numérico.
  final bool taxIdDigitsOnly;

  /// Los tipos de centro entre los que se elige, en el orden en que se ofrecen. Los
  /// mantiene la plataforma: no están fijados en la app.
  final List<CenterTypeOption> centerTypes;

  /// Los términos entre los que elige cómo llamar a quien atiende.
  final List<ClientTermOption> clientTerms;
}
