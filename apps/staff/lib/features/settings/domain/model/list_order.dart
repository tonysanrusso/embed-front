/// La lista con lo que hay en [index] movido [step] sitios: -1, uno arriba; 1, uno abajo.
/// Si no hay a dónde moverlo, la misma lista.
List<T> moved<T>(List<T> items, int index, int step) {
  final target = index + step;
  if (index < 0 ||
      index >= items.length ||
      target < 0 ||
      target >= items.length) {
    return items;
  }
  final next = [...items];
  next.insert(target, next.removeAt(index));
  return next;
}
