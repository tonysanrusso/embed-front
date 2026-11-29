import 'package:intl/intl.dart';

// Punto para los decimales y coma para los miles, como se escribe en Perú.
final _amount = NumberFormat('#,##0.00', 'en_US');

/// Un importe con el símbolo de su moneda, como se escribe en Perú: `S/ 1,250.00`.
///
/// El formato es fijo, el del país de lanzamiento: la librería de formatos no trae el de
/// Perú. Cuando haya centros de otros países saldrá de la región del centro.
String moneyText(double amount, String currency) {
  final symbol = currencySymbol(currency);
  // Espacio de no separación: el símbolo y la cifra no se parten entre dos líneas.
  return '$symbol ${_amount.format(amount)}';
}

/// El símbolo de una moneda: `S/` para `PEN`.
String currencySymbol(String currency) =>
    NumberFormat.simpleCurrency(name: currency).currencySymbol;
