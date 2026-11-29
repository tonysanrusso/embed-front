import 'package:embed_staff/features/settings/domain/model/list_order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sube o baja una cosa un sitio', () {
    expect(moved(['a', 'b', 'c'], 2, -1), ['a', 'c', 'b']);
    expect(moved(['a', 'b', 'c'], 0, 1), ['b', 'a', 'c']);
  });

  test('si no hay a dónde moverla, la lista queda como estaba', () {
    expect(moved(['a', 'b'], 0, -1), ['a', 'b']);
    expect(moved(['a', 'b'], 1, 1), ['a', 'b']);
    expect(moved(['a', 'b'], -1, 1), ['a', 'b']);
  });
}
