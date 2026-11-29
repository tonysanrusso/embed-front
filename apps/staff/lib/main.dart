import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/composition.dart';
import 'core/config/app_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // A pantalla completa: la tablet se dedica a la app y las barras de Android no deben
  // tapar ni quitar sitio. Reaparecen un momento al deslizar desde el borde.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(composeApp(AppConfig.fromEnvironment));
}
