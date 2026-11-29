import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'lo que se dice bajo un campo estrecho se lee entero, no cortado en una línea',
    (tester) async {
      const error = 'Escribe el precio: 120 o 120,50.';
      const helper = 'Con el prefijo del país, empezando por +.';
      useTabletScreen(tester);
      await tester.pumpWidget(
        inApp(
          const Center(
            child: SizedBox(
              width: 200,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(decoration: InputDecoration(errorText: error)),
                  TextField(decoration: InputDecoration(helperText: helper)),
                ],
              ),
            ),
          ),
        ),
      );

      for (final message in [error, helper]) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(message),
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: message);
      }
    },
  );
}
