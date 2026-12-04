import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Lo que está mal no solo se pone en rojo: se hace notar con un toque de atención, corto
/// y que se apaga solo.
void main() {
  setUpAll(loadAppFonts);

  /// Cuánto está apartado de su sitio, de lado, lo que envuelve ese toque de atención.
  double shift(WidgetTester tester, Finder of) => tester
      .widget<Transform>(
        find.descendant(of: of, matching: find.byType(Transform)).first,
      )
      .transform
      .getTranslation()
      .x;

  test('va y vuelve cada vez menos, y acaba en su sitio', () {
    expect(Nudge.offsetAt(0), 0);
    expect(Nudge.offsetAt(1).abs(), lessThan(0.001));
    // Nunca se aparta más de lo dicho, y al final casi no se mueve.
    for (var step = 0; step <= 100; step++) {
      expect(Nudge.offsetAt(step / 100).abs(), lessThanOrEqualTo(Nudge.reach));
    }
    expect(Nudge.offsetAt(0.9).abs(), lessThan(Nudge.offsetAt(0.15).abs()));
  });

  group('un campo', () {
    Widget field({String? error, int? attempt}) => inApp(
      Center(
        child: SizedBox(
          width: 320,
          child: FieldNudge(
            attempt: attempt,
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Nombre',
                errorText: error,
              ),
            ),
          ),
        ),
      ),
    );
    final nudge = find.byType(FieldNudge);

    testWidgets('se mueve cuando pasa a estar mal, y se queda quieto', (
      tester,
    ) async {
      await tester.pumpWidget(field());
      await tester.pump();
      expect(shift(tester, nudge), 0);

      await tester.pumpWidget(field(error: 'Ponle un nombre.'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(shift(tester, nudge).abs(), greaterThan(1));
      expect(find.text('Ponle un nombre.'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(shift(tester, nudge), 0);
    });

    testWidgets('mientras sigue mal no se mueve cada vez que se pinta', (
      tester,
    ) async {
      await tester.pumpWidget(field(error: 'Ponle un nombre.'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(field(error: 'Ponle un nombre.'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(shift(tester, nudge), 0);
    });

    testWidgets('si se insiste sin arreglarlo, vuelve a avisar', (
      tester,
    ) async {
      await tester.pumpWidget(field(error: 'Ponle un nombre.', attempt: 1));
      await tester.pumpAndSettle();

      await tester.pumpWidget(field(error: 'Ponle un nombre.', attempt: 2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(shift(tester, nudge).abs(), greaterThan(1));
      await tester.pumpAndSettle();
    });

    testWidgets('al arreglarlo no se mueve', (tester) async {
      await tester.pumpWidget(field(error: 'Ponle un nombre.'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(field());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(shift(tester, nudge), 0);
    });

    testWidgets('con menos movimiento pedido, se queda en su sitio', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(field());
      await tester.pump();

      await tester.pumpWidget(field(error: 'Ponle un nombre.'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(shift(tester, nudge), 0);
      expect(find.text('Ponle un nombre.'), findsOneWidget);
    });
  });

  group('un aviso', () {
    Widget banner(String text, {bool blocking = true}) => inApp(
      Center(
        child: SizedBox(
          width: 420,
          child: NoticeBanner(text: text, blocking: blocking),
        ),
      ),
    );
    final notice = find.byType(NoticeBanner);

    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find.descendant(of: notice, matching: find.byType(FadeTransition)),
        )
        .opacity
        .value;

    testWidgets('entra con suavidad y, si corta el paso, se hace notar', (
      tester,
    ) async {
      await tester.pumpWidget(banner('Ese PIN ya lo tiene otra persona.'));
      // Está desde el primer momento, para quien lo lee con un lector de pantalla.
      expect(find.text('Ese PIN ya lo tiene otra persona.'), findsOneWidget);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(opacity(tester), inExclusiveRange(0, 1));
      expect(shift(tester, notice).abs(), greaterThan(1));

      await tester.pumpAndSettle();
      expect(opacity(tester), 1);
      expect(shift(tester, notice), 0);
    });

    testWidgets('lo que solo avisa entra igual, sin el toque de atención', (
      tester,
    ) async {
      await tester.pumpWidget(banner('Pide adelanto.', blocking: false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(opacity(tester), inExclusiveRange(0, 1));
      expect(shift(tester, notice), 0);
      await tester.pumpAndSettle();
    });

    testWidgets('si cambia lo que dice, vuelve a avisar', (tester) async {
      await tester.pumpWidget(banner('No se ha podido guardar.'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(banner('Ese nombre ya está en uso.'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(shift(tester, notice).abs(), greaterThan(1));
      await tester.pumpAndSettle();
      expect(opacity(tester), 1);
    });
  });
}
