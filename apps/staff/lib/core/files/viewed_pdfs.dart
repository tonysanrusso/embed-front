import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Borra los PDF que el visor ha dejado en la carpeta temporal de la app.
///
/// El motor que los pinta guarda cada documento que abre en un fichero de esa carpeta y no
/// lo quita. Sin esto, lo que firma una clienta y los tickets se quedarían en la tablet.
/// Si no se puede ahora, se vuelve a intentar al cerrar el siguiente y al arrancar.
Future<void> clearViewedPdfs() async {
  try {
    await deletePdfsIn(await getTemporaryDirectory());
  } on Exception {
    // Sin carpeta temporal a la que llegar no hay nada que borrar.
  }
}

/// Quita los PDF sueltos de [folder]; lo demás no lo toca.
Future<void> deletePdfsIn(Directory folder) async {
  await for (final entry in folder.list()) {
    if (entry is File && entry.path.toLowerCase().endsWith('.pdf')) {
      await entry.delete();
    }
  }
}
