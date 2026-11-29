import 'package:embed_staff/app/stay_on_back.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('el botón «atrás» de Android no saca de la app', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: StayOnBack(child: Text('Agenda'))),
    );

    // La app se hace cargo del «atrás»: el sistema no la cierra.
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pump();
    expect(find.text('Agenda'), findsOneWidget);
  });

  testWidgets('sin ello, «atrás» en la primera pantalla la cerraría', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Text('Agenda')));

    expect(await tester.binding.handlePopRoute(), isFalse);
  });
}
