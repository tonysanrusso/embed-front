/// Un teléfono con prefijo de país, como lo guarda el centro para que el enlace de
/// WhatsApp funcione.
abstract final class PhoneNumber {
  static final _valid = RegExp(r'^\+[1-9][0-9]{6,14}$');
  static final _separators = RegExp(r'[\s().-]');

  /// El teléfono sin espacios ni separadores, o `null` si no lleva prefijo o no es un
  /// número de teléfono.
  static String? normalize(String text) {
    final compact = text.replaceAll(_separators, '');
    return _valid.hasMatch(compact) ? compact : null;
  }
}
