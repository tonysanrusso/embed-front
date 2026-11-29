import 'dart:io';

import 'package:embed_staff/app/app.dart';
import 'package:embed_shared/ui/app_theme.dart';
import 'package:embed_staff/core/ui/client_words.dart';
import 'package:embed_staff/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Carga las tipografías de la app, para que los textos midan lo mismo que en la tablet.
Future<void> loadAppFonts() async {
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

/// Pone la pantalla del test al tamaño para el que se diseña: tablet en horizontal.
void useTabletScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Cómo llama a quien atiende el centro de las pruebas, que es de estética.
const clientas = ClientNoun(
  singular: 'clienta',
  plural: 'clientas',
  feminine: true,
);

/// Una pantalla suelta con el tema y los textos de la app, para probarla sin el acceso.
/// [noun] es cómo llama el centro a quien atiende; sin él, la app usa la forma genérica.
Widget inApp(Widget screen, {ClientNoun? noun = clientas}) => MaterialApp(
  theme: buildAppTheme(),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) =>
      noun == null ? child! : ClientNounScope(noun: noun, child: child!),
  home: Scaffold(body: screen),
);
