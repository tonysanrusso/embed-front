import 'dart:io';

import 'package:embed_staff/core/files/viewed_pdfs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('borra los PDF que deja el visor y nada más', () async {
    final folder = await Directory.systemTemp.createTemp('viewed_pdfs');
    addTearDown(() => folder.delete(recursive: true));
    final signed = File('${folder.path}/8f3a.pdf')..writeAsBytesSync([1, 2]);
    final upper = File('${folder.path}/TICKET.PDF')..writeAsBytesSync([3]);
    final other = File('${folder.path}/foto.jpg')..writeAsBytesSync([4]);
    final nested = Directory('${folder.path}/pdf_renderer_cache')..createSync();

    await deletePdfsIn(folder);

    expect(signed.existsSync(), isFalse);
    expect(upper.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
    expect(nested.existsSync(), isTrue);
  });
}
