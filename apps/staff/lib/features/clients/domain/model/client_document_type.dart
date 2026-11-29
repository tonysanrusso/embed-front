/// Un tipo de documento de identidad admitido en el país del centro.
class ClientDocumentType {
  const ClientDocumentType({
    required this.code,
    required this.name,
    required this.digitsOnly,
  });

  /// Como se guarda: «DNI».
  final String code;

  /// Como se le llama al ofrecerlo: «Carné de extranjería».
  final String name;

  /// Su número son solo cifras: se escribe con el teclado numérico.
  final bool digitsOnly;
}
