import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:pdfx/pdfx.dart';

import '../files/viewed_pdfs.dart';
import 'ticket_printing.dart';
import 'ticket_raster.dart';

/// Los puntos por pulgada de una térmica de tickets.
const _printerDpi = 203;

/// Los puntos de un PDF por pulgada.
const _pdfDpi = 72;

/// Dibuja un ticket en PDF con los puntos de la impresora: cada página, una tira a su
/// tamaño real, tan ancha como lo que la impresora imprime (576 puntos en un rollo de
/// 80 mm, 384 en uno de 58). Lanza [TicketNotPrinted] si el motor no llega a pintarlo.
Future<List<TicketRaster>> rasterizeTicketPdf(Uint8List pdf) async {
  final document = await PdfDocument.openData(pdf);
  try {
    final strips = <TicketRaster>[];
    for (var number = 1; number <= document.pagesCount; number++) {
      final page = await document.getPage(number);
      try {
        strips.add(await _strip(page));
      } finally {
        await page.close();
      }
    }
    return strips;
  } finally {
    await document.close();
    // El motor deja el PDF en la carpeta temporal: un ticket no se queda en la tablet.
    unawaited(clearViewedPdfs());
  }
}

Future<TicketRaster> _strip(PdfPage page) async {
  // Las filas de la impresora van en bytes de ocho puntos: el ancho, a su múltiplo.
  final width = (page.width * _printerDpi / _pdfDpi / 8).round() * 8;
  final height = (page.height * width / page.width).round();
  final picture = await page.render(
    width: width.toDouble(),
    height: height.toDouble(),
    format: PdfPageImageFormat.png,
    backgroundColor: '#FFFFFF',
    forPrint: true,
  );
  if (picture == null) {
    throw const TicketNotPrinted();
  }
  final codec = await ui.instantiateImageCodec(picture.bytes);
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      final rgba = await image.toByteData();
      if (rgba == null) {
        throw const TicketNotPrinted();
      }
      return TicketRaster.fromRgba(
        rgba.buffer.asUint8List(rgba.offsetInBytes, rgba.lengthInBytes),
        width: image.width,
        height: image.height,
      );
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
