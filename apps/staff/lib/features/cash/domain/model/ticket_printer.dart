/// El ancho del rollo de una impresora de tickets.
enum TicketRoll { mm58, mm80 }

/// La impresora de tickets del centro: una térmica de rollo, en el mostrador.
class TicketPrinter {
  const TicketPrinter({
    required this.roll,
    required this.host,
    required this.printOnCharge,
  });

  /// El rollo que lleva: el ticket se le pide en una tira de ese ancho.
  final TicketRoll roll;

  /// Su dirección en la red del centro; `null` si no se le ha puesto.
  final String? host;

  /// El ticket sale solo al cobrar, sin pedirlo.
  final bool printOnCharge;
}
