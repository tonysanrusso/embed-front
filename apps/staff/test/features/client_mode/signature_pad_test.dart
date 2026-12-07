import 'dart:ui';

import 'package:embed_staff/features/client_mode/presentation/widgets/signature_pad.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';

/// El recuadro de la firma con lo que pasa en una tablet de verdad: la mano apoyada
/// mientras se firma con el lápiz, y dos dedos a la vez.
void main() {
  setUpAll(loadAppFonts);

  late SignatureController signature;

  Future<void> pumpPad(WidgetTester tester) async {
    useTabletScreen(tester);
    signature = SignatureController();
    addTearDown(signature.dispose);
    await tester.pumpWidget(
      inApp(
        Center(
          child: SizedBox(
            width: 600,
            child: SignaturePad(
              controller: signature,
              label: 'Firma',
              hint: 'Firma aquí',
              height: 200,
              enabled: true,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('dos dedos a la vez no se mezclan en un trazo', (tester) async {
    await pumpPad(tester);
    final middle = tester.getCenter(find.byType(SignaturePad));

    final first = await tester.startGesture(middle, pointer: 1);
    await first.moveBy(const Offset(40, 0));
    // Un segundo dedo mientras el primero traza: no escribe.
    final second = await tester.startGesture(
      middle + const Offset(0, 50),
      pointer: 2,
    );
    await second.moveBy(const Offset(40, 0));
    await first.moveBy(const Offset(40, 10));
    expect(signature.strokeCount, 1);

    // Levantado el primero, el siguiente toque empieza otro trazo.
    await first.up();
    await second.up();
    final third = await tester.startGesture(middle, pointer: 3);
    await third.up();
    expect(signature.strokeCount, 2);
  });

  testWidgets('con el lápiz, la mano apoyada no escribe', (tester) async {
    await pumpPad(tester);
    final middle = tester.getCenter(find.byType(SignaturePad));

    // La mano se apoya antes de que el lápiz toque, y deja su marca.
    final palm = await tester.startGesture(
      middle + const Offset(120, 60),
      pointer: 1,
    );
    await palm.moveBy(const Offset(6, 2));
    expect(signature.strokeCount, 1);

    // Llega el lápiz: lo de la mano no era firma, y desde aquí solo escribe él.
    final pen = await tester.startGesture(
      middle,
      pointer: 2,
      kind: PointerDeviceKind.stylus,
    );
    await pen.moveBy(const Offset(60, 10));
    await palm.moveBy(const Offset(10, 4));
    expect(signature.strokeCount, 1);
    await pen.up();
    await palm.up();

    // La mano vuelve a rozar el recuadro: sigue sin escribir.
    final brush = await tester.startGesture(middle, pointer: 3);
    await brush.up();
    expect(signature.strokeCount, 1);

    // «Borrar» lo deja como al principio: también se puede firmar con el dedo.
    signature.clear();
    final finger = await tester.startGesture(middle, pointer: 4);
    await finger.up();
    expect(signature.strokeCount, 1);
  });
}
