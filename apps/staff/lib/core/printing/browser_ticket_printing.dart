import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'ticket_printing.dart';

/// La impresión de tickets de este dispositivo: con el navegador.
TicketPrinting systemTicketPrinting() => BrowserTicketPrinting();

/// Imprime con el navegador, en la impresora de tickets que el ordenador tiene instalada:
/// le pasa el PDF y abre su «Imprimir». La dirección de la impresora en la red no se usa:
/// un navegador no abre conexiones con una impresora.
///
/// Con el navegador abierto en modo quiosco de impresión (`--kiosk-printing`) y esa
/// impresora como predeterminada, el ticket sale sin preguntar.
class BrowserTicketPrinting implements TicketPrinting {
  /// Lo que se espera a que el navegador tenga el ticket listo para imprimir.
  static const _patience = Duration(seconds: 15);

  /// El ticket que se mandó a imprimir la última vez: se retira al imprimir el siguiente,
  /// que el navegador lo necesita mientras su «Imprimir» siga abierto.
  ({web.HTMLIFrameElement frame, String address})? _last;

  @override
  bool reaches(String? host) => true;

  @override
  Future<void> print(Uint8List pdf, {required String? host}) async {
    _discardLast();
    try {
      final address = web.URL.createObjectURL(
        web.Blob(
          <JSAny>[pdf.toJS].toJS,
          web.BlobPropertyBag(type: 'application/pdf'),
        ),
      );
      // Un marco que no se ve: el navegador abre en él el PDF con su visor, y es ese
      // visor el que lo imprime, a su tamaño.
      final frame = web.HTMLIFrameElement();
      frame.style
        ..position = 'fixed'
        ..width = '0'
        ..height = '0'
        ..border = '0'
        ..visibility = 'hidden';
      _last = (frame: frame, address: address);
      final loaded = frame.onLoad.first;
      frame.src = address;
      web.document.body!.append(frame);
      await loaded.timeout(_patience);
      frame.contentWindow!
        ..focus()
        ..print();
    } catch (_) {
      // El PDF no ha llegado a cargarse, o el navegador no deja llegar a su ventana. Lo
      // que lanza el navegador no tiene un tipo de Dart: se recoge todo.
      throw const TicketNotPrinted();
    }
  }

  void _discardLast() {
    final last = _last;
    if (last != null) {
      last.frame.remove();
      web.URL.revokeObjectURL(last.address);
      _last = null;
    }
  }
}
