import 'dart:typed_data';

import 'ticket_raster.dart';

// ESC/POS es el lenguaje de las impresoras térmicas de tickets. De él solo hace falta
// imprimir una imagen por filas de puntos: el ticket llega ya dibujado, con sus letras y
// sus tildes, y así no depende de las tipografías ni de las tablas de caracteres de cada
// impresora.

const _esc = 0x1B;
const _gs = 0x1D;

/// Filas que se envían en cada orden de imprimir. La imagen va por tramos, que las
/// impresoras imprimen seguidos, para no pedirle a ninguna una imagen más alta de lo que
/// admite de una vez.
const _bandRows = 240;

/// Líneas en blanco tras el ticket, para que lo impreso pase la cuchilla antes del corte.
const _feedLines = 6;

/// Lo que se le envía a la impresora para que imprima esas tiras, una a continuación de
/// otra, y corte el papel.
Uint8List escPosTicket(List<TicketRaster> strips) {
  final out = BytesBuilder(copy: false)
    // ESC @: la impresora vuelve a su estado de partida.
    ..add(const [_esc, 0x40]);
  for (final strip in strips) {
    for (var row = 0; row < strip.height; row += _bandRows) {
      final rows = strip.height - row < _bandRows
          ? strip.height - row
          : _bandRows;
      out
        // GS v 0: imagen por filas, a tamaño real; el ancho en bytes y el alto en puntos.
        ..add([
          _gs,
          0x76,
          0x30,
          0x00,
          strip.rowBytes & 0xFF,
          strip.rowBytes >> 8,
          rows & 0xFF,
          rows >> 8,
        ])
        ..add(
          Uint8List.sublistView(
            strip.bits,
            row * strip.rowBytes,
            (row + rows) * strip.rowBytes,
          ),
        );
    }
  }
  out
    // ESC d n: avanza n líneas.
    ..add(const [_esc, 0x64, _feedLines])
    // GS V 1: corte parcial. La impresora que no tiene cuchilla lo ignora.
    ..add(const [_gs, 0x56, 0x01]);
  return out.takeBytes();
}
