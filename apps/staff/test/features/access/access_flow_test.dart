import 'dart:ui' show Size;

import 'package:embed_staff/app/app.dart';
import 'package:embed_staff/core/this_device.dart';
import 'package:embed_staff/features/access/application/access_ports.dart';
import 'package:embed_staff/features/access/domain/model/access_failure.dart';
import 'package:embed_staff/features/access/domain/model/app_version.dart';
import 'package:embed_staff/features/access/domain/model/pin_employee.dart';
import 'package:embed_staff/features/agenda/application/agenda_ports.dart';
import 'package:embed_staff/features/cash/application/cash_ports.dart';
import 'package:embed_staff/features/clients/application/clients_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:embed_staff/features/settings/application/settings_ports.dart';
import 'package:embed_staff/features/settings/presentation/widgets/setup_pane.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show BoxDecoration, BoxShape, Container, TextField;
import 'package:embed_shared/api/no_retry.dart';
import 'package:embed_shared/ui/app_colors.dart';

import '../../support/app_harness.dart';
import '../settings/support/settings_fakes.dart';
import '../agenda/support/agenda_fakes.dart';
import '../cash/support/cash_fakes.dart';
import '../clients/support/clients_fakes.dart';
import 'support/access_fakes.dart';

/// La app entera, del acceso a la primera pantalla, con servidores de mentira.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpApp(
    WidgetTester tester, {
    String? deviceToken,
    AppVersion minVersion = const AppVersion(1, 0, 0),
    ThisDevice device = ThisDevice.tablet,
    bool readyToBook = true,
    FakeAccessGateway? access,
    FakeAgendaGateway? agenda,
  }) async {
    useTabletScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          accessGatewayProvider.overrideWithValue(
            (access ?? FakeAccessGateway())..minVersion = minVersion,
          ),
          installedAppProvider.overrideWithValue(FakeInstalledApp()),
          thisDeviceProvider.overrideWithValue(device),
          identityProviderProvider.overrideWithValue(FakeIdentityProvider()),
          deviceTokenStoreProvider.overrideWithValue(
            MemoryDeviceTokenStore(deviceToken),
          ),
          agendaGatewayProvider.overrideWithValue(
            agenda ?? FakeAgendaGateway(),
          ),
          offlineOutboxProvider.overrideWithValue(FakeOfflineOutbox()),
          clientsGatewayProvider.overrideWithValue(FakeClientsGateway()),
          cashGatewayProvider.overrideWithValue(FakeCashGateway()),
          setupGatewayProvider.overrideWithValue(
            FakeSetupGateway()..ready = readyToBook,
          ),
        ],
        child: const EmbedApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typePin(WidgetTester tester, String pin) async {
    for (final digit in pin.split('')) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
  }

  Future<void> enterAsRosa(WidgetTester tester) async {
    await tester.tap(find.text('Rosa Mendoza'));
    await tester.pump();
    await typePin(tester, '1357');
  }

  testWidgets('en la versión web lo que se vincula es un ordenador', (
    tester,
  ) async {
    await pumpApp(tester, device: ThisDevice.computer);

    expect(find.text('Vincula este ordenador'), findsOneWidget);
    expect(find.text('Nombre del ordenador'), findsOneWidget);
    expect(find.textContaining('tablet'), findsNothing);
  });

  testWidgets('un dispositivo sin vincular pide vincularlo y abre la sesión', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Vincula esta tablet'), findsOneWidget);

    await tester.tap(find.text('Entrar con mi cuenta'));
    await tester.pumpAndSettle();
    expect(
      find.text('Escribe un nombre de hasta 80 caracteres.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Tablet de recepción');
    await tester.tap(find.text('Entrar con mi cuenta'));
    await tester.pumpAndSettle();

    // Lo primero que se ve al entrar es la agenda del día.
    expect(find.text('miércoles, 18 de noviembre'), findsOneWidget);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Valeria Quispe'), findsOneWidget);
  });

  testWidgets(
    'quien administra un centro que aún no puede dar citas empieza por la puesta en marcha',
    (tester) async {
      await pumpApp(tester, readyToBook: false);
      await tester.enterText(find.byType(TextField), 'Tablet de recepción');
      await tester.tap(find.text('Entrar con mi cuenta'));
      await tester.pumpAndSettle();

      // Ni la agenda, que está vacía, ni su cuenta: lo que le toca hacer.
      expect(find.byType(SetupPane), findsOneWidget);
      expect(find.text('Hola, Valeria Quispe'), findsNothing);
    },
  );

  testWidgets(
    'quien administra y entra sin PIN se pone el suyo sin teclear uno actual',
    (tester) async {
      final access = FakeAccessGateway()..administratorHasPin = false;
      await pumpApp(tester, access: access);
      await tester.enterText(find.byType(TextField), 'Tablet de recepción');
      await tester.tap(find.text('Entrar con mi cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();

      expect(find.text('Cambiar mi PIN'), findsNothing);
      await tester.tap(find.text('Poner mi PIN'));
      await tester.pumpAndSettle();
      // Solo el nuevo: no tiene uno actual.
      expect(find.text('PIN actual'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), '4815');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(access.pinChanges, [(current: null, next: '4815')]);
      expect(
        find.text('PIN puesto. Desde ahora entras con él.'),
        findsOneWidget,
      );
      // Ya lo tiene: la próxima vez es cambiarlo, con el actual.
      await tester.tap(find.text('Cambiar mi PIN'));
      await tester.pumpAndSettle();
      expect(find.text('PIN actual'), findsOneWidget);
    },
  );

  testWidgets('una app que el servidor ya no admite solo pide actualizarse', (
    tester,
  ) async {
    await pumpApp(
      tester,
      deviceToken: 'token',
      minVersion: const AppVersion(2, 0, 0),
    );

    expect(find.text('Actualiza la app'), findsOneWidget);
    expect(find.text('¿QUIÉN ERES?'), findsNothing);
  });

  testWidgets('con la tablet en vertical se pide girarla', (tester) async {
    await pumpApp(tester, deviceToken: 'token');
    expect(find.text('¿QUIÉN ERES?'), findsOneWidget);

    tester.view.physicalSize = const Size(800, 1280);
    await tester.pumpAndSettle();

    expect(
      find.text('Gira la tablet para usarla en horizontal.'),
      findsOneWidget,
    );
    expect(find.text('¿QUIÉN ERES?'), findsNothing);
  });

  testWidgets(
    'la pantalla de PIN dice de qué centro es la tablet antes de que nadie entre',
    (tester) async {
      await pumpApp(tester, deviceToken: 'token');

      expect(find.text('¿QUIÉN ERES?'), findsOneWidget);
      expect(find.text('ESTÉTICA LUMIÈRE'), findsOneWidget);
    },
  );

  testWidgets(
    'si el equipo no llega por la red, lo dice, y reintentar lo vuelve a pedir',
    (tester) async {
      await pumpApp(
        tester,
        deviceToken: 'token',
        access: FakeAccessGateway()
          ..rosterFailure = const AccessFailure(
            AccessFailureReason.unreachable,
          ),
      );
      // No es un fallo cualquiera: es la red, y se dice.
      expect(
        find.text(
          'No hay conexión con el servidor. Comprueba el wifi e inténtalo de nuevo.',
        ),
        findsOneWidget,
      );
      expect(find.text('¿QUIÉN ERES?'), findsNothing);

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('¿QUIÉN ERES?'), findsOneWidget);
      expect(find.text('Rosa Mendoza'), findsOneWidget);
    },
  );

  Future<void> enterAsValeria(WidgetTester tester) async {
    await tester.tap(find.text('Valeria Quispe'));
    await tester.pump();
    await typePin(tester, '2580');
  }

  testWidgets(
    'quien atiende y lleva el mostrador, con más profesionales, empieza por la agenda',
    (tester) async {
      await pumpApp(tester, deviceToken: 'token');
      await enterAsValeria(tester);

      // «Mi día» solo está en la barra: lo que se ve es la agenda de todas.
      expect(find.text('Mi día'), findsOneWidget);
      expect(find.text('CAJA'), findsNothing);
    },
  );

  testWidgets(
    'quien atiende y lleva el mostrador, si es la única que atiende, empieza por su día',
    (tester) async {
      await pumpApp(
        tester,
        deviceToken: 'token',
        agenda: FakeAgendaGateway()..attending = 1,
      );
      await enterAsValeria(tester);

      // Su día es el del centro: se abre por él, con la caja a la vista.
      expect(find.text('Mi día'), findsNWidgets(2));
      expect(find.text('CAJA'), findsOneWidget);
    },
  );

  testWidgets('sin tocar un nombre, teclear no escribe: dice dónde tocar', (
    tester,
  ) async {
    await pumpApp(tester, deviceToken: 'token');
    final dots = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).color == AppColors.accent &&
          (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
    );

    final still = tester.getTopLeft(find.text('Rosa Mendoza')).dx;
    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // La lista se sacude para que se vea dónde tocar.
    expect(tester.getTopLeft(find.text('Rosa Mendoza')).dx, isNot(still));
    await tester.pumpAndSettle();
    expect(dots, findsNothing);
    expect(find.text('Toca tu nombre para entrar'), findsOneWidget);

    await tester.tap(find.text('Rosa Mendoza'));
    await tester.pump();
    await tester.tap(find.text('1'));
    await tester.pump();
    expect(dots, findsOneWidget);
  });

  testWidgets('si solo una persona tiene PIN, sale ya elegida', (tester) async {
    final access = FakeAccessGateway()
      ..roster = const [
        PinEmployee(id: 'rosa', fullName: 'Rosa Mendoza', hasPin: true),
        PinEmployee(id: 'valeria', fullName: 'Valeria Quispe', hasPin: false),
      ];
    await pumpApp(tester, deviceToken: 'token', access: access);

    expect(find.text('Toca tu nombre para entrar'), findsNothing);
    expect(find.text('Introduce tu PIN'), findsOneWidget);
    await typePin(tester, '1357');
    expect(find.text('Bloquear'), findsOneWidget);
  });

  testWidgets('un PIN incorrecto lo dice y no deja entrar', (tester) async {
    await pumpApp(tester, deviceToken: 'token');

    await tester.tap(find.text('Rosa Mendoza'));
    await tester.pump();
    await typePin(tester, '0000');

    expect(find.text('PIN incorrecto.'), findsOneWidget);
    expect(find.text('Bloquear'), findsNothing);
  });

  testWidgets('quien bloquea la sesión vuelve con su PIN a donde estaba', (
    tester,
  ) async {
    await pumpApp(tester, deviceToken: 'token');
    await enterAsRosa(tester);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Rosa Mendoza'), findsOneWidget);

    await tester.tap(find.text('Bloquear'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Rosa Mendoza'), findsNothing);
    expect(find.text('¿QUIÉN ERES?'), findsOneWidget);

    // Aparece ya elegida: solo teclea el PIN, y sigue en la sección que dejó.
    await typePin(tester, '1357');
    expect(find.text('Hola, Rosa Mendoza'), findsOneWidget);
  });

  testWidgets('tres minutos sin tocar la pantalla bloquean la sesión', (
    tester,
  ) async {
    await pumpApp(tester, deviceToken: 'token');
    await enterAsRosa(tester);

    // La agenda se sigue poniendo al día sola, pero eso no cuenta como uso.
    await tester.pump(const Duration(minutes: 2));
    expect(find.text('Bloquear'), findsOneWidget);

    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('¿QUIÉN ERES?'), findsOneWidget);
  });
}
