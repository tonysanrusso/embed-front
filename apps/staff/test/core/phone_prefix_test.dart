import 'package:embed_staff/core/phone/phone_prefix.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a un número sin prefijo se le pone el del país del centro', () {
    expect(withCountryPrefix('987 654 321', '+51'), '+51987654321');
    expect(withCountryPrefix('(01) 444-5566', '+51'), '+51014445566');
  });

  test('el que ya lo trae se respeta', () {
    expect(withCountryPrefix('+34 600 000 000', '+51'), '+34600000000');
    expect(withCountryPrefix('0034600000000', '+51'), '+34600000000');
    // Con sus cifras delante, sin el signo: un número nacional no es tan largo.
    expect(withCountryPrefix('51987654321', '+51'), '+51987654321');
  });

  test('sin nada escrito, o sin saber el país, se deja como está', () {
    expect(withCountryPrefix('', '+51'), '');
    expect(withCountryPrefix('987654321', ''), '987654321');
  });
}
