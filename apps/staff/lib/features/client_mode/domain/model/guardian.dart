/// La madre, el padre o el tutor que acompaña a una clienta menor de edad y firma con ella.
class Guardian {
  const Guardian({required this.name, required this.document});

  final String name;

  /// Su documento de identidad, tal como lo escribe: «DNI 40112233».
  final String document;
}
