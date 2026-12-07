import 'dart:typed_data';

/// Un ticket punto a punto, como lo imprime una térmica: cada punto, negro o blanco.
class TicketRaster {
  const TicketRaster._(this.rowBytes, this.height, this.bits);

  /// De una imagen en RGBA (con el alfa ya multiplicado, como la da el motor gráfico),
  /// sobre papel blanco: negro lo que queda más oscuro que el gris medio. Las filas en
  /// blanco del final no se guardan, que solo gastarían papel.
  factory TicketRaster.fromRgba(
    Uint8List rgba, {
    required int width,
    required int height,
  }) {
    final rowBytes = (width + 7) ~/ 8;
    final bits = Uint8List(rowBytes * height);
    var printed = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final pixel = (y * width + x) * 4;
        // Luz del punto, de 0 a 255, con lo transparente dejando ver el papel.
        final light =
            (rgba[pixel] * 299 +
                    rgba[pixel + 1] * 587 +
                    rgba[pixel + 2] * 114) ~/
                1000 +
            (255 - rgba[pixel + 3]);
        if (light < _middleGrey) {
          bits[y * rowBytes + (x >> 3)] |= 0x80 >> (x & 7);
          printed = y + 1;
        }
      }
    }
    return TicketRaster._(
      rowBytes,
      printed,
      Uint8List.sublistView(bits, 0, rowBytes * printed),
    );
  }

  static const _middleGrey = 128;

  /// Los bytes de cada fila: ocho puntos en cada uno, el de la izquierda en el bit alto.
  final int rowBytes;

  /// Las filas de puntos.
  final int height;

  /// Las filas, una detrás de otra; un bit a uno es un punto negro.
  final Uint8List bits;
}
