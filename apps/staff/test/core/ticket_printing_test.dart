import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:embed_staff/core/printing/esc_pos.dart';
import 'package:embed_staff/core/printing/network_ticket_printing.dart';
import 'package:embed_staff/core/printing/ticket_printing.dart';
import 'package:embed_staff/core/printing/ticket_raster.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Una imagen en RGBA con esos puntos: `#` negro, `.` blanco, `-` gris claro, `+` gris
/// oscuro y un espacio, transparente.
Uint8List rgba(List<String> rows) => Uint8List.fromList([
  for (final row in rows)
    for (final dot in row.split(''))
      ...switch (dot) {
        '#' => const [0, 0, 0, 255],
        '.' => const [255, 255, 255, 255],
        '-' => const [200, 200, 200, 255],
        '+' => const [60, 60, 60, 255],
        _ => const [0, 0, 0, 0],
      },
]);

TicketRaster raster(List<String> rows) => TicketRaster.fromRgba(
  rgba(rows),
  width: rows.first.length,
  height: rows.length,
);

void main() {
  group('el ticket punto a punto', () {
    test('ocho puntos van en cada byte, el de la izquierda en el bit alto', () {
      final ticket = raster(['#.......', '.......#', '#.#.#.#.']);

      expect(ticket.rowBytes, 1);
      expect(ticket.height, 3);
      expect(ticket.bits, [0x80, 0x01, 0xAA]);
    });

    test('un ancho que no es múltiplo de ocho se completa en blanco', () {
      final ticket = raster(['##########', '.........#']);

      expect(ticket.rowBytes, 2);
      expect(ticket.bits, [0xFF, 0xC0, 0x00, 0x40]);
    });

    test(
      'es negro lo más oscuro que el gris medio, y lo transparente, papel',
      () {
        final ticket = raster(['#+-. ', '    #']);

        expect(ticket.bits, [0xC0, 0x08]);
      },
    );

    test(
      'las filas en blanco del final no se guardan, y las de en medio sí',
      () {
        final ticket = raster([
          '#.......',
          '........',
          '.#......',
          '........',
          '        ',
        ]);

        expect(ticket.height, 3);
        expect(ticket.bits, [0x80, 0x00, 0x40]);
      },
    );

    test('una imagen en blanco no tiene nada que imprimir', () {
      final ticket = raster(['........', '........']);

      expect(ticket.height, 0);
      expect(ticket.bits, isEmpty);
    });
  });

  group('lo que se le envía a la impresora', () {
    test('empieza de cero, imprime la imagen, avanza el papel y lo corta', () {
      final ticket = escPosTicket([
        raster(['#.......', '.......#']),
      ]);

      expect(ticket, [
        0x1B, 0x40, // ESC @
        0x1D, 0x76, 0x30, 0x00, 1, 0, 2, 0, // GS v 0: 1 byte de ancho, 2 filas
        0x80, 0x01,
        0x1B, 0x64, 6, // ESC d 6
        0x1D, 0x56, 0x01, // GS V 1
      ]);
    });

    test('una imagen alta va por tramos de 240 filas, sin perder ninguna', () {
      // 576 puntos de ancho, como un rollo de 80 mm, y 500 filas, cada una con su número.
      const rowBytes = 72;
      const height = 500;
      final image = Uint8List(rowBytes * 8 * height * 4);
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < rowBytes * 8; x++) {
          // En cada fila, negros los puntos de los bits de su número, repetidos.
          final black = ((y + 1) >> (x % 9)) & 1 == 1;
          final at = (y * rowBytes * 8 + x) * 4;
          image.fillRange(at, at + 3, black ? 0 : 255);
          image[at + 3] = 255;
        }
      }
      final strip = TicketRaster.fromRgba(
        image,
        width: rowBytes * 8,
        height: height,
      );

      final ticket = escPosTicket([strip]);

      final rows = BytesBuilder();
      final bands = <int>[];
      var at = 2;
      while (ticket[at] == 0x1D && ticket[at + 1] == 0x76) {
        expect(ticket.sublist(at, at + 4), [0x1D, 0x76, 0x30, 0x00]);
        expect(ticket[at + 4] + ticket[at + 5] * 256, rowBytes);
        final band = ticket[at + 6] + ticket[at + 7] * 256;
        bands.add(band);
        rows.add(ticket.sublist(at + 8, at + 8 + band * rowBytes));
        at += 8 + band * rowBytes;
      }
      expect(bands, [240, 240, 20]);
      expect(rows.takeBytes(), strip.bits);
      expect(ticket.sublist(at), [0x1B, 0x64, 6, 0x1D, 0x56, 0x01]);
    });

    test(
      'las tiras de varias páginas salen seguidas y se corta una sola vez',
      () {
        final ticket = escPosTicket([
          raster(['#.......']),
          raster(['.#......']),
        ]);

        expect(ticket, [
          0x1B,
          0x40,
          0x1D,
          0x76,
          0x30,
          0x00,
          1,
          0,
          1,
          0,
          0x80,
          0x1D,
          0x76,
          0x30,
          0x00,
          1,
          0,
          1,
          0,
          0x40,
          0x1B,
          0x64,
          6,
          0x1D,
          0x56,
          0x01,
        ]);
      },
    );
  });

  group('la impresión por la red', () {
    final pdf = Uint8List.fromList([37, 80, 68, 70]);

    Future<List<TicketRaster>> drawn(Uint8List pdf) async => [
      raster(['#.......', '.......#']),
    ];

    /// Una impresora de mentira en este equipo: guarda lo que recibe de cada conexión.
    Future<({ServerSocket server, Future<List<int>> received})> printer({
      bool hangsUp = true,
    }) async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final received = Completer<List<int>>();
      server.listen((client) {
        final bytes = <int>[];
        client.listen(
          bytes.addAll,
          onDone: () {
            received.complete(bytes);
            if (hangsUp) {
              client.destroy();
            }
          },
        );
      });
      addTearDown(server.close);
      return (server: server, received: received.future);
    }

    test('solo llega a una impresora que tiene dirección', () {
      final printing = NetworkTicketPrinting(rasterize: drawn);

      expect(printing.reaches('192.168.1.50'), isTrue);
      expect(printing.reaches(null), isFalse);
    });

    test('le envía el ticket dibujado, en ESC/POS', () async {
      final (:server, :received) = await printer();
      final printing = NetworkTicketPrinting(
        rasterize: drawn,
        port: server.port,
      );

      await printing.print(pdf, host: '127.0.0.1');

      expect(await received, escPosTicket(await drawn(pdf)));
    });

    test('acaba aunque la impresora no cierre la conexión', () async {
      final (:server, :received) = await printer(hangsUp: false);
      final printing = NetworkTicketPrinting(
        rasterize: drawn,
        port: server.port,
      );

      await printing
          .print(pdf, host: '127.0.0.1')
          .timeout(const Duration(seconds: 5));

      expect(await received, hasLength(18));
    });

    test('si no hay impresora en esa dirección, el ticket no sale', () async {
      // Un puerto en el que ya no escucha nadie.
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;
      await server.close();
      final printing = NetworkTicketPrinting(
        rasterize: drawn,
        port: port,
        patience: const Duration(seconds: 2),
      );

      await expectLater(
        printing.print(pdf, host: '127.0.0.1'),
        throwsA(isA<TicketNotPrinted>()),
      );
    });

    test('sin dirección no hay adónde enviarlo', () async {
      final printing = NetworkTicketPrinting(rasterize: drawn);

      await expectLater(
        printing.print(pdf, host: null),
        throwsA(isA<TicketNotPrinted>()),
      );
    });

    test('si el PDF no se puede dibujar, el ticket no sale', () async {
      final (:server, received: _) = await printer();
      final printing = NetworkTicketPrinting(
        rasterize: (pdf) async => throw PlatformException(code: 'PDF_RENDER'),
        port: server.port,
      );

      await expectLater(
        printing.print(pdf, host: '127.0.0.1'),
        throwsA(isA<TicketNotPrinted>()),
      );
    });
  });
}
