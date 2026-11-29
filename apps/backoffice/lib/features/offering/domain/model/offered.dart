/// Algo que la plataforma ofrece a los centros para que elijan: lleva un código que no
/// cambia, un orden, y se puede retirar.
abstract interface class Offered {
  String get code;

  /// El orden en que se ofrece, de menor a mayor.
  int get order;

  /// Se ofrece. Retirado deja de ofrecerse, pero lo conservan los centros que ya lo tienen.
  bool get active;
}

/// El orden que hay que darle a cada cosa para que la lista quede así, sin tocar las que
/// ya están en su sitio. Las posiciones van de uno en uno, desde 1.
Map<String, int> ordersFor(List<Offered> wanted) => {
  for (final (index, item) in wanted.indexed)
    if (item.order != index + 1) item.code: index + 1,
};
