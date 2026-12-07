import 'package:embed_backoffice/features/platform/application/platform_ports.dart';
import 'package:embed_backoffice/features/platform/domain/model/panel_member.dart';
import 'package:embed_backoffice/features/platform/domain/model/panel_team_failure.dart';
import 'package:embed_backoffice/features/platform/presentation/panel_team_screen.dart';
import 'package:embed_shared/api/no_retry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_panel_team_gateway.dart';
import '../../support/panel_harness.dart';

/// Quién entra al panel, llevado por un superadmin.
void main() {
  setUpAll(loadPanelFonts);

  late FakePanelTeamGateway gateway;

  setUp(() => gateway = FakePanelTeamGateway());

  Future<void> pumpScreen(WidgetTester tester) async {
    useDesktopScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [panelTeamGatewayProvider.overrideWithValue(gateway)],
        child: inPanel(const PanelTeamScreen(currentUserId: 'marta')),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('para dar acceso hacen falta un nombre y un correo que lo parezca', () {
    NewPanelMember draft(String name, String email) =>
        NewPanelMember(fullName: name, email: email, superadmin: false);

    expect(draft('Lucía Paredes', ' lucia@embed.test ').valid, isTrue);
    expect(draft('  ', 'lucia@embed.test').valid, isFalse);
    expect(draft('Lucía Paredes', 'lucia@embed').valid, isFalse);
  });

  testWidgets('enseña quién entra, qué es y si ya ha entrado', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Marta Salas'), findsOneWidget);
    expect(find.text('Superadmin'), findsOneWidget);
    expect(find.textContaining('Última vez:'), findsOneWidget);
    expect(find.text('Irene Campos'), findsOneWidget);
    expect(find.text('Soporte'), findsOneWidget);
    expect(find.text('Aún no ha entrado'), findsOneWidget);
    // A quien tiene la sesión no se le ofrece quitarse el acceso.
    expect(find.text('Eres tú'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Quitar acceso'), findsOneWidget);
  });

  testWidgets(
    'da acceso a alguien de soporte y dice que la invitación ha salido',
    (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Añadir persona'));
      await tester.pumpAndSettle();

      final invite = find.widgetWithText(FilledButton, 'Dar acceso');
      expect(tester.widget<FilledButton>(invite).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre y apellidos'),
        'Lucía Paredes',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Correo con el que entra'),
        'Lucia@Embed.test',
      );
      await tester.pumpAndSettle();
      await tester.tap(invite);
      await tester.pumpAndSettle();

      expect(gateway.members.last.email, 'lucia@embed.test');
      expect(gateway.members.last.superadmin, isFalse);
      expect(
        find.text('Invitación enviada a lucia@embed.test.'),
        findsOneWidget,
      );
      expect(find.text('Lucía Paredes'), findsOneWidget);
      expect(find.text('Nueva persona'), findsNothing);
    },
  );

  testWidgets(
    'si tras dar acceso no llega el equipo, el acceso no se da por fallido',
    (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Añadir persona'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre y apellidos'),
        'Lucía Paredes',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Correo con el que entra'),
        'lucia@embed.test',
      );
      await tester.pumpAndSettle();
      // La invitación sale, y es la lista la que no vuelve.
      gateway.listFailure = const PanelTeamFailure(
        PanelTeamFailureReason.unreachable,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Dar acceso'));
      await tester.pumpAndSettle();

      // Se dice que ha salido y no se ofrece repetirla: saldría «correo ya en uso».
      expect(
        find.text('Invitación enviada a lucia@embed.test.'),
        findsOneWidget,
      );
      expect(find.text('Nueva persona'), findsNothing);
      expect(gateway.members, hasLength(3));
      // El equipo de antes de guardar no es el que hay: se dice y se vuelve a pedir.
      expect(find.text('No se ha podido cargar el equipo.'), findsOneWidget);
      expect(find.text('Marta Salas'), findsNothing);

      gateway.listFailure = null;
      await tester.tap(find.widgetWithText(OutlinedButton, 'Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Lucía Paredes'), findsOneWidget);
    },
  );

  testWidgets('si el correo no sale lo dice, y un correo repetido no entra', (
    tester,
  ) async {
    gateway.emailGoesOut = false;
    await pumpScreen(tester);

    Future<void> add(String email) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Añadir persona'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre y apellidos'),
        'Lucía Paredes',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Correo con el que entra'),
        email,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Dar acceso'));
      await tester.pumpAndSettle();
    }

    await add('lucia@embed.test');
    expect(
      find.textContaining('el correo de invitación no ha salido'),
      findsOneWidget,
    );

    await add('irene@embed.test');
    expect(
      find.text('Ya hay alguien del equipo con ese correo.'),
      findsOneWidget,
    );
    // El alta sigue abierta, para corregirlo.
    expect(find.text('Nueva persona'), findsOneWidget);
  });

  testWidgets('reenvía la invitación a quien aún no ha entrado', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Reenviar invitación'));
    await tester.pumpAndSettle();

    expect(gateway.reissued, ['irene']);
    expect(find.text('Invitación enviada a irene@embed.test.'), findsOneWidget);
  });

  testWidgets('quita el acceso después de decir que sí, y lo devuelve', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Quitar acceso'));
    await tester.pumpAndSettle();
    // Todavía no ha pasado nada.
    expect(gateway.members.last.active, isTrue);
    await tester.tap(find.widgetWithText(FilledButton, 'Sí, quitar acceso'));
    await tester.pumpAndSettle();

    expect(gateway.members.last.active, isFalse);
    expect(find.text('Sin acceso'), findsOneWidget);
    expect(find.text('Irene Campos ya no entra al panel.'), findsOneWidget);
    // Sin acceso no hay invitación que reenviar.
    expect(
      find.widgetWithText(TextButton, 'Reenviar invitación'),
      findsNothing,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Devolver acceso'));
    await tester.pumpAndSettle();
    expect(gateway.members.last.active, isTrue);
    expect(find.text('Sin acceso'), findsNothing);
  });

  testWidgets('lo que el servidor no acepta se dice tal cual', (tester) async {
    await pumpScreen(tester);
    gateway.saveFailure = const PanelTeamFailure(
      PanelTeamFailureReason.notPending,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Reenviar invitación'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ya ha entrado alguna vez'), findsOneWidget);
  });

  testWidgets('si el equipo no carga se puede reintentar', (tester) async {
    gateway.listFailure = const PanelTeamFailure(
      PanelTeamFailureReason.unreachable,
    );
    await pumpScreen(tester);
    expect(find.text('No se ha podido cargar el equipo.'), findsOneWidget);

    gateway.listFailure = null;
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Marta Salas'), findsOneWidget);
  });
}
