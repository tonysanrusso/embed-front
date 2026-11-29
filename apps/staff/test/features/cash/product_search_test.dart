import 'package:embed_staff/features/cash/domain/model/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const products = [
    Product(id: 'p1', name: 'Sérum de vitamina C', price: 90),
    Product(id: 'p2', name: 'Crema hidratante', price: 60),
    Product(id: 'p3', name: 'Protector solar', price: 75),
  ];

  List<String> found(String typed) => [
    for (final product in productsMatching(products, typed)) product.id,
  ];

  test('se encuentra por cualquier parte del nombre, sin mirar tildes ni mayúsculas', () {
    expect(found('serum'), ['p1']);
    expect(found('  VITAMINA '), ['p1']);
    expect(found('r'), ['p1', 'p2', 'p3']);
    expect(found('crema h'), ['p2']);
  });

  test('sin nada escrito salen todos, y si nada coincide, ninguno', () {
    expect(found(''), ['p1', 'p2', 'p3']);
    expect(found('champú'), isEmpty);
  });
}
