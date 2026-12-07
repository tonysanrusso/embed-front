import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lo que este dispositivo hace con la impresora de tickets del centro, una térmica de
/// rollo. Una tablet le envía el ticket por la red del centro, a su dirección; un
/// ordenador lo imprime con el navegador, en la impresora que tiene instalada.
abstract interface class TicketPrinting {
  /// Si desde este dispositivo se puede imprimir en una impresora que tiene esa dirección
  /// en la red del centro; [host] es `null` si no se le ha puesto ninguna.
  bool reaches(String? host);

  /// Imprime un ticket, que llega en PDF y ya compuesto en una tira del ancho del rollo.
  /// Lanza [TicketNotPrinted] si no se ha podido.
  Future<void> print(Uint8List pdf, {required String? host});
}

/// El ticket no ha llegado a la impresora: está apagada, no está en la red del centro, su
/// dirección no es esa, o el dispositivo no puede imprimir.
class TicketNotPrinted implements Exception {
  const TicketNotPrinted();
}

// Con qué se imprime se decide en la raíz de composición (lib/app/composition.dart), y
// los tests ponen su doble: el de verdad necesita una impresora.
final ticketPrintingProvider = Provider<TicketPrinting>(
  (ref) =>
      throw UnimplementedError('ticketPrintingProvider sin implementación'),
);
