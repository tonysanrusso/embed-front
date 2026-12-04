import 'cents.dart';

/// Lo que un comprobante pide saber de quien compra.
enum BuyerNeed {
  /// Nada: sus datos son opcionales.
  none,

  /// Su documento.
  identity,

  /// Su documento de contribuyente y su razón social.
  taxpayer,
}

/// Un comprobante que el centro puede dar al cobrar (en Perú, boleta o factura).
class SaleDocumentType {
  const SaleDocumentType({
    required this.code,
    required this.name,
    required this.requiresTaxpayer,
    required this.identityAbove,
    required this.preferred,
  });

  final String code;
  final String name;

  /// Pide siempre el documento de contribuyente y la razón social.
  final bool requiresTaxpayer;

  /// Importe a partir del cual pide el documento de quien compra; `null` si nunca.
  final double? identityAbove;

  /// Es el que se da si no se elige otro.
  final bool preferred;

  /// Lo que pide de quien compra en una venta de ese total.
  BuyerNeed needFor(double total) {
    final above = identityAbove;
    if (requiresTaxpayer) {
      return BuyerNeed.taxpayer;
    }
    return above != null && toCents(total) > toCents(above)
        ? BuyerNeed.identity
        : BuyerNeed.none;
  }
}

/// Un tipo de documento con el que se identifica a quien compra.
class BuyerDocumentType {
  const BuyerDocumentType({
    required this.code,
    required this.name,
    required this.company,
    required this.digitsOnly,
  });

  final String code;
  final String name;

  /// Es de contribuyente (en Perú, el RUC), no de persona.
  final bool company;

  /// Su número son solo cifras: se escribe con el teclado numérico.
  final bool digitsOnly;
}

/// Lo que se ofrece al elegir el comprobante de un cobro.
class DocumentOptions {
  const DocumentOptions({required this.types, required this.buyerTypes});

  final List<SaleDocumentType> types;
  final List<BuyerDocumentType> buyerTypes;

  /// El que sale elegido: el que el país propone o, si el centro no lo emite, el primero.
  SaleDocumentType? get preferred =>
      types.where((type) => type.preferred).firstOrNull ?? types.firstOrNull;

  /// Los tipos de documento que valen para lo que el comprobante pide.
  List<BuyerDocumentType> buyerTypesFor(BuyerNeed need) => [
    for (final type in buyerTypes)
      if (type.company == (need == BuyerNeed.taxpayer)) type,
  ];
}

/// Quien compra, tal como constará en el comprobante. Los textos van ya sin espacios de
/// sobra; vacío es que no se ha puesto.
class Buyer {
  const Buyer({
    this.documentType,
    this.documentNumber = '',
    this.name = '',
    this.address = '',
  });

  /// Código del tipo de su documento; `null` si no se identifica con ninguno.
  final String? documentType;
  final String documentNumber;

  /// Nombre o razón social.
  final String name;
  final String address;

  bool get identified => documentType != null && documentNumber.isNotEmpty;

  /// No se ha puesto nada de ella.
  bool get blank => !identified && name.isEmpty && address.isEmpty;

  /// Tiene lo que el comprobante pide. El formato del número lo comprueba el servidor.
  bool covers(BuyerNeed need) => switch (need) {
    BuyerNeed.none => true,
    BuyerNeed.identity => identified,
    BuyerNeed.taxpayer => identified && name.isNotEmpty,
  };
}

/// El comprobante que se pidió al cobrar una venta: cuál, a nombre de quién y su número.
class ChargedDocument {
  const ChargedDocument({required this.typeName, this.buyer, this.number});

  /// Boleta de venta, Factura…
  final String typeName;

  /// A nombre de quién va; `null` si no se pusieron sus datos.
  final Buyer? buyer;

  /// Su serie y número, «F001-00000045»; `null` mientras se emite fuera y no se anota.
  final String? number;
}

/// El comprobante elegido para un cobro y, si se ponen, los datos de quien compra.
class SaleDocument {
  const SaleDocument({required this.typeCode, this.buyer});

  final String typeCode;
  final Buyer? buyer;
}

/// Lo que ya se sabe de la clienta para no escribirlo otra vez: sus datos como persona,
/// los fiscales que tenga guardados y el email de su ficha.
class BuyerHints {
  const BuyerHints({this.person, this.taxpayer, this.email});

  final Buyer? person;
  final Buyer? taxpayer;

  /// A dónde enviarle el ticket.
  final String? email;
}
