import 'package:embed_shared/ui/widgets/tap_outside_unfocus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// El teclado de la tablet se cierra al tocar fuera del campo en el que se escribe.
void main() {
  var pressed = 0;

  /// Dos campos, un rato en blanco y un botón, con o sin lo que cierra el teclado.
  Widget screen({required bool dismissing}) => MaterialApp(
    builder: (context, child) =>
        dismissing ? TapOutsideUnfocus(child: child!) : child!,
    home: Scaffold(
      body: Column(
        children: [
          const TextField(key: ValueKey('uno')),
          const TextField(key: ValueKey('dos')),
          const SizedBox(key: ValueKey('fuera'), height: 120, width: 300),
          FilledButton(onPressed: () => pressed++, child: const Text('Seguir')),
        ],
      ),
    ),
  );

  bool focused(WidgetTester tester, String field) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(ValueKey(field)),
          matching: find.byType(EditableText),
        ),
      )
      .focusNode
      .hasFocus;

  setUp(() => pressed = 0);

  testWidgets('al tocar fuera, el campo suelta el foco y el teclado se va', (
    tester,
  ) async {
    await tester.pumpWidget(screen(dismissing: true));
    await tester.tap(find.byKey(const ValueKey('uno')));
    await tester.pump();
    expect(focused(tester, 'uno'), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.byKey(const ValueKey('fuera')), warnIfMissed: false);
    await tester.pump();
    expect(focused(tester, 'uno'), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('pasar a otro campo no es tocar fuera: se sigue escribiendo', (
    tester,
  ) async {
    await tester.pumpWidget(screen(dismissing: true));
    await tester.tap(find.byKey(const ValueKey('uno')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('dos')));
    await tester.pump();

    expect(focused(tester, 'dos'), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('lo que se toca hace lo suyo, además de cerrar el teclado', (
    tester,
  ) async {
    await tester.pumpWidget(screen(dismissing: true));
    await tester.tap(find.byKey(const ValueKey('uno')));
    await tester.pump();
    await tester.tap(find.text('Seguir'));
    await tester.pump();

    expect(pressed, 1);
    expect(focused(tester, 'uno'), isFalse);
  });

  testWidgets('sin ello, en una tablet el teclado se queda', (tester) async {
    await tester.pumpWidget(screen(dismissing: false));
    await tester.tap(find.byKey(const ValueKey('uno')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('fuera')), warnIfMissed: false);
    await tester.pump();

    expect(focused(tester, 'uno'), isTrue);
  });
}
