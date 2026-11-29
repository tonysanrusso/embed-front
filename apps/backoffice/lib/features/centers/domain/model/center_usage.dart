/// Cuánto usa un centro la plataforma: su equipo y sus tablets, y lo que lleva de mes.
class CenterUsage {
  const CenterUsage({
    required this.staff,
    required this.devices,
    required this.monthStart,
    required this.appointments,
    required this.sales,
    required this.salesAmount,
    required this.currency,
  });

  /// Personas en activo en su equipo, y tablets y navegadores vinculados.
  final int staff;
  final int devices;

  /// El primer día del mes que se cuenta, en la hora del centro.
  final DateTime monthStart;

  /// Citas del mes que no se cancelaron ni se quedaron sin presentarse.
  final int appointments;

  /// Ventas cobradas en el mes y lo que suman, en la moneda del centro.
  final int sales;
  final double salesAmount;
  final String currency;
}
