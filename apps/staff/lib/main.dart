import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/composition.dart';
import 'core/config/app_config.dart';
import 'core/files/viewed_pdfs.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // A pantalla completa: la tablet se dedica a la app y las barras de Android no deben
  // tapar ni quitar sitio. Reaparecen un momento al deslizar desde el borde.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Por si la app se cerró con un documento abierto: no se queda en la tablet.
  unawaited(clearViewedPdfs());
  runApp(composeApp(AppConfig.fromEnvironment));
}
