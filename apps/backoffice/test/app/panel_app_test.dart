import 'package:embed_backoffice/features/platform/application/platform_ports.dart';
import 'package:embed_backoffice/app/app.dart';
import 'package:embed_backoffice/features/access/application/access_ports.dart';
import 'package:embed_backoffice/features/access/domain/model/access_failure.dart';
import 'package:embed_backoffice/features/access/domain/model/panel_user.dart';
import 'package:embed_backoffice/features/centers/application/centers_ports.dart';
import 'package:embed_backoffice/features/offering/application/offering_ports.dart';
import 'package:embed_backoffice/features/offering/domain/model/center_type.dart';
import 'package:embed_backoffice/features/offering/domain/model/client_term.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../support/fake_app_versions_gateway.dart';
import '../support/fake_access.dart';
import '../support/fake_base_catalogs_gateway.dart';
import '../support/fake_base_texts_gateway.dart';
import '../support/fake_centers_gateway.dart';
import '../support/fake_offering.dart';
import '../support/fake_panel_team_gateway.dart';
import '../support/panel_harness.dart';

void main() {
  setUpAll(loadPanelFonts);

  late FakeIdentityProvider identity;
  late FakeSessionGateway session;

  setUp(() {
    identity = FakeIdentityProvider();
    session = FakeSessionGateway();
  });

  Future<void> start(WidgetTester tester) async {
    useDesktopScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          identityProviderProvider.overrideWithValue(identity),
          sessionGatewayProvider.overrideWithValue(session),
          centersGatewayProvider.overrideWithValue(FakeCentersGateway()),
          centerTypesGatewayProvider.overrideWithValue(
            FakeCenterTypesGateway({
              'AESTHETIC': const CenterTypeData(name: 'Estética'),
            }),
          ),
          baseCatalogsGatewayProvider.overrideWithValue(
            FakeBaseCatalogsGateway(),
          ),
          baseTextsGatewayProvider.overrideWithValue(FakeBaseTextsGateway()),
          appVersionsGatewayProvider.overrideWithValue(
            FakeAppVersionsGateway(),
          ),
          panelTeamGatewayProvider.overrideWithValue(FakePanelTeamGateway()),
          clientTermsGatewayProvider.overrideWithValue(
            FakeClientTermsGateway({
              'CLIENTA': const ClientTermData(
                singular: 'clienta',
                plural: 'clientas',
                feminine: true,
              ),
            }),
          ),
        ],
        child: const PanelApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();
  }

  testWidgets('se entra con la cuenta de la plataforma y se ve el panel', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Panel de plataforma'), findsOneWidget);
    expect(find.byType(NoticeBanner), findsNothing);

    await signIn(tester);

    expect(session.opened, ['token-de-identidad']);
    expect(find.text('Marta Salas'), findsOneWidget);
    expect(find.text('Superadmin'), findsOneWidget);
    expect(find.text('Todavía no hay ningún centro.'), findsOneWidget);
  });

  testWidgets('a la izquierda se pasa de una sección a otra', (tester) async {
    await start(tester);
    await signIn(tester);
    expect(find.text('LO QUE SE OFRECE A LOS CENTROS'), findsOneWidget);

    await tester.tap(find.text('Tipos de centro'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Nuevo tipo'), findsOneWidget);
    expect(find.text('Estética'), findsOneWidget);

    await tester.tap(find.text('Vocabulario'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Nuevo término'), findsOneWidget);
    expect(find.text('clienta · clientas'), findsOneWidget);

    await tester.tap(find.text('Catálogo base'));
    await tester.pumpAndSettle();
    expect(find.text('Sin catálogo'), findsOneWidget);

    await tester.tap(find.text('Textos base'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Nuevo texto'), findsOneWidget);
    expect(find.text('Todavía no hay ningún texto base.'), findsOneWidget);

    // Y, aparte de lo que se ofrece, la versión de la propia app.
    expect(find.text('LA APP'), findsOneWidget);
    await tester.tap(find.text('Versión de la app'));
    await tester.pumpAndSettle();
    expect(find.text('APP DE LA TABLET'), findsOneWidget);

    await tester.tap(find.text('Centros'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Nuevo centro'), findsOneWidget);
  });

  testWidgets('un superadmin lleva el equipo del panel', (tester) async {
    await start(tester);
    await signIn(tester);

    await tester.tap(find.text('Equipo del panel'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Añadir persona'), findsOneWidget);
    expect(find.text('Eres tú'), findsOneWidget);
  });

  testWidgets('quien es de soporte lo ve dicho junto a su nombre', (
    tester,
  ) async {
    session.user = const PanelUser(
      id: 'irene',
      fullName: 'Irene Campos',
      superadmin: false,
    );
    await start(tester);
    await signIn(tester);

    expect(find.text('Irene Campos'), findsOneWidget);
    expect(find.text('Soporte'), findsOneWidget);
    // El equipo del panel solo lo lleva un superadmin.
    expect(find.text('Equipo del panel'), findsNothing);
  });

  testWidgets('una cuenta que no es del equipo de la plataforma no entra', (
    tester,
  ) async {
    session.failure = const AccessFailure(AccessFailureReason.notPanelUser);
    await start(tester);
    await signIn(tester);

    expect(
      find.text('Esa cuenta no es de nadie del equipo de la plataforma.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });

  testWidgets('cerrar la ventana sin identificarse no es un fallo', (
    tester,
  ) async {
    identity.token = null;
    await start(tester);
    await signIn(tester);

    expect(session.opened, isEmpty);
    expect(find.byType(NoticeBanner), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });

  testWidgets('si la identificación falla, se dice y se puede reintentar', (
    tester,
  ) async {
    identity.fails = true;
    await start(tester);
    await signIn(tester);

    expect(
      find.text('No se ha completado la identificación. Vuelve a intentarlo.'),
      findsOneWidget,
    );

    identity.fails = false;
    await signIn(tester);
    expect(find.text('Marta Salas'), findsOneWidget);
  });

  testWidgets('sin conexión con el servidor, se dice', (tester) async {
    session.failure = const AccessFailure(AccessFailureReason.unreachable);
    await start(tester);
    await signIn(tester);

    expect(
      find.text(
        'No hay conexión con el servidor. Comprueba la red y vuelve a intentarlo.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('cuando la sesión caduca se vuelve a la entrada, y se dice', (
    tester,
  ) async {
    await start(tester);
    await signIn(tester);

    session.expire();
    await tester.pumpAndSettle();

    expect(
      find.text('La sesión ha caducado. Vuelve a entrar.'),
      findsOneWidget,
    );
    expect(find.text('Marta Salas'), findsNothing);
    expect(session.closed, 1);
  });

  testWidgets('«Salir» cierra la sesión y vuelve a la entrada', (tester) async {
    await start(tester);
    await signIn(tester);

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();

    expect(session.closed, 1);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
    expect(find.byType(NoticeBanner), findsNothing);
  });
}
