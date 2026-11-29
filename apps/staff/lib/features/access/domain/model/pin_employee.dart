/// Una persona del centro en la pantalla de PIN.
class PinEmployee {
  const PinEmployee({
    required this.id,
    required this.fullName,
    required this.hasPin,
  });

  final String id;
  final String fullName;

  /// Sin PIN no puede entrar hasta que una administradora se lo ponga.
  final bool hasPin;
}
