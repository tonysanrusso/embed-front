import 'package:embed_staff/core/ui/money_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('los importes se escriben como en Perú, con el símbolo delante', () {
    expect(moneyText(65, 'PEN'), 'S/ 65.00');
    expect(moneyText(1250.5, 'PEN'), 'S/ 1,250.50');
    expect(moneyText(0, 'PEN'), 'S/ 0.00');
  });
}
