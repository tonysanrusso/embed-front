/// Los importes llegan y se envían con dos decimales. Para repartirlos o compararlos sin
/// arrastrar errores de coma flotante, se pasan a céntimos enteros.
int toCents(double amount) => (amount * 100).round();

double fromCents(int cents) => cents / 100;
