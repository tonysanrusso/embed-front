import 'package:embed_staff/core/ui/widgets/fit_or_scroll.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Algo con estado propio: cuenta cuántas veces se ha creado.
class _Counted extends StatefulWidget {
  const _Counted();

  static int created = 0;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    _Counted.created++;
  }

  @override
  Widget build(BuildContext context) => const TextField();
}

void main() {
  testWidgets(
    'al salir el teclado el contenido no se crea de nuevo: conserva lo escrito y el foco',
    (tester) async {
      _Counted.created = 0;
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: FitOrScroll(minHeight: 600, child: _Counted())),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Ninguna');
      expect(_Counted.created, 1);

      // El teclado ocupa casi la mitad de la tablet: ya no cabe, y se desliza.
      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(_Counted.created, 1);
      expect(find.text('Ninguna'), findsOneWidget);
      // El campo que se estaba escribiendo sigue siendo el que tiene el foco.
      expect(
        find.descendant(
          of: find.byType(TextField),
          matching: find.byWidgetPredicate(
            (widget) => widget is Focus && widget.focusNode?.hasFocus == true,
          ),
        ),
        findsWidgets,
      );

      // Y al recogerse, tampoco.
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(_Counted.created, 1);
      expect(find.text('Ninguna'), findsOneWidget);
    },
  );
}
