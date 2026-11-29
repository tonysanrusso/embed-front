/// Un producto de los que el centro vende.
class Product {
  const Product({required this.id, required this.name, required this.price});

  final String id;
  final String name;

  /// Lo que vale una unidad, con el impuesto incluido.
  final double price;
}

/// A partir de cuántos productos se ofrece buscar entre ellos: menos caben a la vista.
const productSearchFrom = 9;

/// Los productos cuyo nombre contiene lo escrito, sin distinguir mayúsculas ni tildes. Sin
/// nada escrito, todos.
List<Product> productsMatching(List<Product> products, String typed) {
  final wanted = _plain(typed.trim());
  if (wanted.isEmpty) {
    return products;
  }
  return [
    for (final product in products)
      if (_plain(product.name).contains(wanted)) product,
  ];
}

const _accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u'};

String _plain(String text) => text.toLowerCase().split('').map((letter) {
  return _accents[letter] ?? letter;
}).join();
