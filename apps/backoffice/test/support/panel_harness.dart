import 'dart:io';

import 'package:embed_backoffice/app/app.dart';
import 'package:embed_backoffice/l10n/app_localizations.dart';
import 'package:embed_shared/ui/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Carga las tipografías del panel, para que los textos midan lo mismo que en el navegador.
Future<void> loadPanelFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  const weights = {
    'Manrope': [300, 400, 500, 600],
    'Inter': [400, 500, 600],
  };
  for (final MapEntry(key: family, value: list) in weights.entries) {
    final loader = FontLoader(family);
    for (final weight in list) {
      final bytes = File(
        '../../packages/embed_shared/lib/fonts/$family-$weight.ttf',
      ).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

/// Pone la pantalla del test al tamaño para el que se diseña: un portátil.
void useDesktopScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Una pantalla suelta con el tema y los textos del panel, para probarla sin el acceso.
Widget inPanel(Widget screen) => MaterialApp(
  theme: buildAppTheme(),
  localizationsDelegates: panelLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: screen),
);
