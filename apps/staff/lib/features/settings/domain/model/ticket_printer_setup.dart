/// El ancho del rollo de una impresora de tickets.
enum PrinterRoll { mm58, mm80 }

/// La impresora de tickets del centro, como se configura: una térmica de rollo, en el
/// mostrador.
class TicketPrinterSetup {
  const TicketPrinterSetup({
    required this.roll,
    required this.host,
    required this.printOnCharge,
  });

  static const _maxHostLength = 253;
  static final _hostShape = RegExp(
    r'^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$',
  );

  /// Si eso puede ser la dirección de una impresora en una red: una IP (`192.168.1.50`) o
  /// un nombre (`impresora-caja.local`), sin puerto ni nada más.
  static bool isHost(String text) =>
      text.length <= _maxHostLength && _hostShape.hasMatch(text);

  /// El rollo que lleva.
  final PrinterRoll roll;

  /// Su dirección en la red del centro, a la que las tablets le envían el ticket; `null`
  /// si solo se imprime desde un ordenador, con la impresora que tenga instalada.
  final String? host;

  /// El ticket sale solo al cobrar, sin pedirlo.
  final bool printOnCharge;

  @override
  bool operator ==(Object other) =>
      other is TicketPrinterSetup &&
      other.roll == roll &&
      other.host == host &&
      other.printOnCharge == printOnCharge;

  @override
  int get hashCode => Object.hash(roll, host, printOnCharge);
}
