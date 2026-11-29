import 'package:embed_backoffice/features/platform/application/platform_ports.dart';
import 'package:embed_backoffice/features/platform/domain/model/app_version.dart';
import 'package:embed_backoffice/features/platform/domain/model/platform_failure.dart';
import 'package:embed_backoffice/features/platform/presentation/app_versions_screen.dart';
import 'package:embed_shared/api/no_retry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_app_versions_gateway.dart';
import '../../support/panel_harness.dart';

/// La versión mínima de la app, desde el panel.
void main() {
  setUpAll(loadPanelFonts);

  late FakeAppVersionsGateway gateway;

  Future<void> pumpScreen(WidgetTester tester, {bool superadmin = true}) async {
    useDesktopScreen(tester);
    gateway = FakeAppVersionsGateway();
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [appVersionsGatewayProvider.overrideWithValue(gateway)],
        child: inPanel(AppVersionsScreen(superadmin: superadmin)),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('una versión son tres números separados por puntos', () {
    expect(AppVersion.valid('1.4.0'), isTrue);
    expect(AppVersion.valid(' 12.0.3 '), isTrue);
    expect(AppVersion.valid('1.4'), isFalse);
    expect(AppVersion.valid('v1.4.0'), isFalse);
    expect(AppVersion.valid('1.4.0-beta'), isFalse);
    expect(AppVersion.valid(''), isFalse);
  });

  testWidgets('enseña la de la tablet y la de la web', (tester) async {
    await pumpScreen(tester);

    expect(find.text('APP DE LA TABLET'), findsOneWidget);
    expect(find.text('VERSIÓN WEB'), findsOneWidget);
    expect(find.text('Se admite desde la 1.0.0.'), findsNWidgets(2));
  });

  testWidgets('un superadmin la cambia, después de decir que sí', (
    tester,
  ) async {
    await pumpScreen(tester);
    final change = find.widgetWithText(
      FilledButton,
      'Cambiar la versión mínima',
    );
    // Sin cambiar nada no hay nada que guardar.
    expect(tester.widget<FilledButton>(change.first).onPressed, isNull);

    // Lo que no es una versión no se puede pedir.
    await tester.enterText(find.byType(TextField).first, '1.4');
    await tester.pump();
    expect(
      find.text('Escríbela con tres números separados por puntos: 1.4.0.'),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(change.first).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, '1.4.0');
    await tester.pump();
    await tester.tap(change.first);
    await tester.pump();
    // Antes de guardar se dice lo que va a pasar.
    expect(
      find.textContaining(
        'Las apps anteriores a la 1.4.0 dejarán de funcionar',
      ),
      findsOneWidget,
    );
    expect(gateway.minimums[AppKind.tablet], '1.0.0');

    await tester.tap(find.text('Sí, exigir la 1.4.0'));
    await tester.pumpAndSettle();
    expect(gateway.minimums[AppKind.tablet], '1.4.0');
    expect(gateway.minimums[AppKind.web], '1.0.0');
    expect(find.text('Se admite desde la 1.4.0.'), findsOneWidget);
  });

  testWidgets('se puede decir que no, y no cambia nada', (tester) async {
    await pumpScreen(tester);
    await tester.enterText(find.byType(TextField).first, '2.0.0');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Cambiar la versión mínima').first,
    );
    await tester.pump();
    await tester.tap(find.text('Cancelar'));
    await tester.pump();

    expect(gateway.minimums[AppKind.tablet], '1.0.0');
    expect(find.text('Sí, exigir la 2.0.0'), findsNothing);
  });

  testWidgets('quien es de soporte la ve, pero no la cambia', (tester) async {
    await pumpScreen(tester, superadmin: false);

    expect(find.text('Se admite desde la 1.0.0.'), findsNWidgets(2));
    expect(find.text('Solo un superadmin puede cambiarla.'), findsNWidgets(2));
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('si no se puede guardar lo dice, y sigue como estaba', (
    tester,
  ) async {
    await pumpScreen(tester);
    gateway.saveFailure = const PlatformFailure(
      PlatformFailureReason.unreachable,
    );
    await tester.enterText(find.byType(TextField).first, '1.4.0');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Cambiar la versión mínima').first,
    );
    await tester.pump();
    await tester.tap(find.text('Sí, exigir la 1.4.0'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No hay conexión con el servidor'),
      findsOneWidget,
    );
    expect(find.text('Se admite desde la 1.0.0.'), findsNWidgets(2));
  });
}
