/// El importe escrito en un campo, con punto o con coma para los céntimos; `null` si no es
/// un importe, si es negativo o si lleva más de dos decimales.
double? parseAmount(String text) {
  final clean = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(clean)) {
    return null;
  }
  return double.parse(clean);
}

/// Un número tal como se lee: sin decimales si no los tiene, y con coma si los tiene.
String numberText(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toString().replaceAll('.', ',');
