import 'offered.dart';

/// Lo que se dice de un término: su singular, su plural, cómo concuerda y si se ofrece.
class ClientTermData {
  const ClientTermData({
    required this.singular,
    required this.plural,
    required this.feminine,
    this.active = true,
  });

  final String singular;
  final String plural;

  /// Concuerda en femenino («la clienta»); si no, en masculino, que hace de genérico.
  final bool feminine;
  final bool active;

  bool get valid => singular.trim().isNotEmpty && plural.trim().isNotEmpty;

  /// Como se guarda: sin espacios de más y en minúsculas, que la mayúscula la pone la app
  /// donde toca.
  ClientTermData get normalized => ClientTermData(
    singular: singular.trim().toLowerCase(),
    plural: plural.trim().toLowerCase(),
    feminine: feminine,
    active: active,
  );
}

/// Una palabra con la que un centro puede llamar a quien atiende: clienta, paciente.
class ClientTerm implements Offered {
  const ClientTerm({
    required this.code,
    required this.order,
    required this.data,
  });

  @override
  final String code;
  @override
  final int order;
  final ClientTermData data;

  @override
  bool get active => data.active;
}
