import 'dart:typed_data';

import 'package:embed_staff/core/printing/ticket_printing.dart';

/// Una impresión de tickets de mentira. Como una tablet, solo llega a una impresora que
/// tiene dirección en la red; con [needsHost] a `false`, como un ordenador, que imprime
/// con la que tiene instalada.
class FakeTicketPrinting implements TicketPrinting {
  FakeTicketPrinting({this.needsHost = true});

  final bool needsHost;

  /// La impresora está apagada: lo que se le mande no sale.
  bool off = false;

  /// Lo que se ha impreso: cuánto ocupaba y a qué dirección se mandó.
  final printed = <({int bytes, String? host})>[];

  @override
  bool reaches(String? host) => !needsHost || host != null;

  @override
  Future<void> print(Uint8List pdf, {required String? host}) async {
    if (off) {
      throw const TicketNotPrinted();
    }
    printed.add((bytes: pdf.length, host: host));
  }
}
