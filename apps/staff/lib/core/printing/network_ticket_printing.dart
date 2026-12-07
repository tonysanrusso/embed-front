import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;

import 'esc_pos.dart';
import 'pdf_ticket_raster.dart';
import 'ticket_printing.dart';
import 'ticket_raster.dart';

/// La impresión de tickets de este dispositivo: por la red del centro.
TicketPrinting systemTicketPrinting() =>
    const NetworkTicketPrinting(rasterize: rasterizeTicketPdf);

/// Imprime en una térmica conectada a la red del centro, por cable o por wifi: le abre una
/// conexión a su puerto de impresión y le envía el ticket dibujado, en ESC/POS. Vale para
/// cualquier impresora de tickets de red, sin instalar nada en la tablet.
class NetworkTicketPrinting implements TicketPrinting {
  const NetworkTicketPrinting({
    required this.rasterize,
    this.port = rawPrintingPort,
    this.patience = const Duration(seconds: 6),
  });

  /// El puerto en el que las impresoras de red reciben lo que se imprime tal cual.
  static const rawPrintingPort = 9100;

  /// Dibuja el PDF con los puntos de la impresora, una tira por página.
  final Future<List<TicketRaster>> Function(Uint8List pdf) rasterize;

  final int port;

  /// Lo que se espera a la impresora en cada paso antes de darla por perdida.
  final Duration patience;

  @override
  bool reaches(String? host) => host != null;

  @override
  Future<void> print(Uint8List pdf, {required String? host}) async {
    if (host == null) {
      throw const TicketNotPrinted();
    }
    Socket? socket;
    try {
      final ticket = escPosTicket(await rasterize(pdf));
      socket = await Socket.connect(host, port, timeout: patience);
      // Lo que la impresora conteste no se usa, pero se lee para que no se le acumule.
      socket.drain<void>().ignore();
      socket.add(ticket);
      await socket.flush().timeout(patience);
      await socket.close().timeout(patience);
    } on IOException {
      throw const TicketNotPrinted();
    } on TimeoutException {
      throw const TicketNotPrinted();
    } on PlatformException {
      // El motor del dispositivo no ha podido dibujar el PDF.
      throw const TicketNotPrinted();
    } finally {
      socket?.destroy();
    }
  }
}
