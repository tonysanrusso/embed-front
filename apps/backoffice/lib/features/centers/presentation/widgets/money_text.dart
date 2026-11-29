import 'package:intl/intl.dart';

/// Un importe en la moneda de un centro, escrito como se escribe en su país. [locale] es
/// el idioma del centro (`es-PE`).
String moneyText(
  double amount, {
  required String currency,
  required String locale,
}) {
  final wanted = locale.replaceAll('-', '_');
  if (NumberFormat.localeExists(wanted)) {
    return NumberFormat.simpleCurrency(
      locale: wanted,
      name: currency,
    ).format(amount);
  }
  // Un país cuya forma de escribir los números no viene con `intl` (Perú): los números
  // como en Latinoamérica, con el símbolo delante y separado, que es como se escribe allí.
  final symbol = NumberFormat.simpleCurrency(locale: 'es_419', name: currency);
  final digits = NumberFormat.decimalPatternDigits(
    locale: 'es_419',
    decimalDigits: symbol.decimalDigits,
  );
  return '${symbol.currencySymbol} ${digits.format(amount)}';
}
