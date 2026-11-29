import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

void main() {
  BoxDecoration pillOf(WidgetTester tester) =>
      tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(StatusTag),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  Future<void> pump(WidgetTester tester, Widget tag) =>
      tester.pumpWidget(inApp(Center(child: tag)));

  testWidgets('cada tono se pinta con su color, y el texto se lee entero', (
    tester,
  ) async {
    for (final tone in StatusTone.values) {
      await pump(tester, StatusTag('Por cobrar', tone: tone));
      final text = tester.widget<Text>(find.text('Por cobrar'));
      expect(text.style?.color, tone.foreground, reason: tone.name);
      expect(pillOf(tester).color, tone.background, reason: tone.name);
    }
  });

  testWidgets('lo que ya no cuenta va sin relleno, solo con borde', (
    tester,
  ) async {
    await pump(tester, const StatusTag('Retirado', tone: StatusTone.inactive));
    final pill = pillOf(tester);
    expect(pill.color, AppColors.white);
    expect((pill.border! as Border).top.color, AppColors.line);
  });

  testWidgets('lo que está pasando es la única rellena', (tester) async {
    await pump(tester, const StatusTag('En curso', tone: StatusTone.active));
    expect(pillOf(tester).color, AppColors.accent);
    expect(
      tester.widget<Text>(find.text('En curso')).style?.color,
      AppColors.white,
    );
  });

  testWidgets(
    'sobre una tarjeta de su mismo tono se aclara, y la pequeña es más baja',
    (tester) async {
      await pump(
        tester,
        const StatusTag(
          'Por cobrar',
          tone: StatusTone.attention,
          small: true,
          onCard: true,
        ),
      );
      expect(pillOf(tester).color, AppColors.white);
      expect(tester.getSize(find.byType(StatusTag)).height, 20);

      await pump(
        tester,
        const StatusTag('Por cobrar', tone: StatusTone.attention),
      );
      expect(tester.getSize(find.byType(StatusTag)).height, 24);
    },
  );
}
