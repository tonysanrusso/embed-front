import 'package:embed_staff/features/access/domain/model/app_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lee una versión semántica', () {
    expect(AppVersion.parse('1.4.2'), const AppVersion(1, 4, 2));
    expect(AppVersion.parse('2.0'), const AppVersion(2, 0, 0));
    // El número de compilación y las etiquetas no cuentan.
    expect(AppVersion.parse('1.4.2+37'), const AppVersion(1, 4, 2));
    expect(AppVersion.parse('1.4.2-beta'), const AppVersion(1, 4, 2));
  });

  test('compara por mayor, menor y parche, no como texto', () {
    expect(const AppVersion(1, 9, 0) < const AppVersion(1, 10, 0), isTrue);
    expect(const AppVersion(1, 4, 9) < const AppVersion(1, 5, 0), isTrue);
    expect(const AppVersion(2, 0, 0) < const AppVersion(1, 99, 99), isFalse);
    expect(const AppVersion(1, 4, 0) < const AppVersion(1, 4, 0), isFalse);
  });
}
