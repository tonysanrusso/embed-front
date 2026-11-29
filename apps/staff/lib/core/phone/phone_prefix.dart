import 'package:flutter_riverpod/flutter_riverpod.dart';

/// El prefijo telefónico del país del centro, con su signo: `+51`. Vacío mientras no se
/// sabe de qué centro es la sesión. Lo fija la raíz de composición (lib/app/composition.dart)
/// a partir del centro de quien ha entrado.
final phonePrefixProvider = Provider<String>((ref) => '');

final _separators = RegExp(r'[\s().-]');

/// El teléfono tal como se ha escrito, con el prefijo del país si no lo traía: en un centro
/// casi todos los números son del país, y nadie los escribe con él. El servidor los guarda
/// siempre con prefijo, que es como los usa WhatsApp.
///
/// Uno que ya lo trae —con su `+`, con `00`, o con sus cifras delante de un número que sin
/// ellas ya estaría completo— se respeta. Sin [prefix] se deja como está.
String withCountryPrefix(String typed, String prefix) {
  final compact = typed.replaceAll(_separators, '');
  if (compact.isEmpty || prefix.isEmpty || compact.startsWith('+')) {
    return compact;
  }
  if (compact.startsWith('00')) {
    return '+${compact.substring(2)}';
  }
  final digits = prefix.substring(1);
  // Ya trae el prefijo, sin el signo: un número nacional no es tan largo.
  if (compact.startsWith(digits) && compact.length > digits.length + 8) {
    return '+$compact';
  }
  return '$prefix$compact';
}
