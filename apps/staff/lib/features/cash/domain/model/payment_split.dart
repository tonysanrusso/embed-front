import 'cents.dart';

/// Lo que queda de [due] después de lo escrito para los demás métodos: es lo que se lleva
/// el último. Un importe que aún no se ha escrito cuenta como cero. Sale negativo si lo
/// escrito pasa de lo que se debe.
double restAfter(double due, Iterable<double?> typed) => fromCents(
  typed.fold(toCents(due), (rest, amount) => rest - toCents(amount ?? 0)),
);
