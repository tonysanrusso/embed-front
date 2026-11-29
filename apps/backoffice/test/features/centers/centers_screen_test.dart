import 'package:embed_backoffice/core/today.dart';
import 'package:embed_backoffice/features/centers/application/centers_ports.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_row.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_status.dart';
import 'package:embed_backoffice/features/centers/domain/model/centers_failure.dart';
import 'package:embed_backoffice/features/centers/presentation/centers_screen.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/fake_centers_gateway.dart';
import '../../support/panel_harness.dart';

final _lumiere = CenterRow(
  id: 'lumiere',
  tradeName: 'Estética Lumière',
  status: CenterStatus.trial,
  ownerName: 'Carla Núñez',
  ownerEmail: 'carla@lumiere.test',
  trialEndsOn: DateTime(2026, 11, 24),
);
final _patio = CenterRow(
  id: 'patio',
  tradeName: 'Barbería El Patio',
  status: CenterStatus.active,
  ownerName: 'Diego Ramos',
  ownerEmail: 'diego@elpatio.test',
  paidUntil: DateTime(2026, 12, 31),
);
final _dermalis = CenterRow(
  id: 'dermalis',
  tradeName: 'Clínica Dermalis',
  status: CenterStatus.suspended,
  ownerEmail: 'lucia@dermalis.test',
  paidUntil: DateTime(2026, 10, 31),
);
final _nova = CenterRow(
  id: 'nova',
  tradeName: 'Spa Nova',
  status: CenterStatus.active,
  ownerName: 'Irene Campos',
  ownerEmail: 'irene@nova.test',
  paidUntil: DateTime(2026, 11, 10),
);

void main() {
  setUpAll(loadPanelFonts);

  Future<void> open(WidgetTester tester, FakeCentersGateway gateway) async {
    useDesktopScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          centersGatewayProvider.overrideWithValue(gateway),
          todayProvider.overrideWithValue(DateTime(2026, 11, 21)),
          datePickerProvider.overrideWithValue(
            (
              context, {
              required title,
              required initial,
              required first,
            }) async => DateTime(2027, 1, 15),
          ),
        ],
        child: inPanel(const CentersScreen(superadmin: true)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Color? colorOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  StatusTone toneOf(WidgetTester tester, String label) =>
      tester.widget<StatusTag>(find.widgetWithText(StatusTag, label)).tone;

  Finder field(String label) => find.widgetWithText(TextField, label);

  Finder createButton() => find.widgetWithText(FilledButton, 'Dar de alta');

  bool canCreate(WidgetTester tester) =>
      tester.widget<FilledButton>(createButton()).onPressed != null;

  Future<void> openNew(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Nuevo centro'));
    await tester.pumpAndSettle();
  }

  Future<void> fillNew(WidgetTester tester, {String? country}) async {
    await tester.enterText(field('Nombre comercial'), 'Uñas Coral');
    await tester.enterText(field('Nombre y apellidos'), 'Paula Vega');
    await tester.enterText(field('Correo'), 'paula@coral.test');
    if (country != null) {
      await tester.tap(find.text(country));
    }
    await tester.pumpAndSettle();
  }

  Future<void> create(WidgetTester tester) async {
    await tester.ensureVisible(createButton());
    await tester.tap(createButton());
    await tester.pumpAndSettle();
  }

  group('la lista', () {
    testWidgets('cada centro dice su estado, hasta cuándo y quién lo lleva', (
      tester,
    ) async {
      await open(
        tester,
        FakeCentersGateway(rows: [_lumiere, _patio, _dermalis, _nova]),
      );

      expect(find.text('Estética Lumière'), findsOneWidget);
      expect(find.text('Carla Núñez · carla@lumiere.test'), findsOneWidget);
      // Sin nombre de quien lo lleva, queda su correo.
      expect(find.text('lucia@dermalis.test'), findsOneWidget);
      expect(find.text('4 centros'), findsOneWidget);
      // Cada estado, con el tono de lo que significa: en prueba es lo normal al empezar.
      expect(toneOf(tester, 'En prueba'), StatusTone.info);
      expect(toneOf(tester, 'Suspendido'), StatusTone.critical);
      expect(find.widgetWithText(StatusTag, 'Activo'), findsNWidgets(2));
    });

    testWidgets('lo que vence pronto o ya venció lleva su etiqueta', (
      tester,
    ) async {
      await open(
        tester,
        FakeCentersGateway(rows: [_lumiere, _patio, _dermalis, _nova]),
      );

      expect(toneOf(tester, 'Vence en 3 días'), StatusTone.attention);
      expect(toneOf(tester, 'Pago vencido'), StatusTone.critical);
      // La fecha va siempre como texto, sin color.
      expect(colorOf(tester, 'En prueba hasta el 24 nov 2026'), AppColors.ink);
      expect(colorOf(tester, 'Pagado hasta el 10 nov 2026'), AppColors.ink);
      expect(colorOf(tester, 'Pagado hasta el 31 dic 2026'), AppColors.ink);
      // Suspendido: ya lo dice su estado.
      expect(colorOf(tester, 'Pagado hasta el 31 oct 2026'), AppColors.ink);
    });

    testWidgets('se filtra por estado', (tester) async {
      await open(
        tester,
        FakeCentersGateway(rows: [_lumiere, _patio, _dermalis, _nova]),
      );

      await tester.tap(find.text('Activos'));
      await tester.pumpAndSettle();

      expect(find.text('Barbería El Patio'), findsOneWidget);
      expect(find.text('Spa Nova'), findsOneWidget);
      expect(find.text('Estética Lumière'), findsNothing);
      expect(find.text('2 centros'), findsOneWidget);

      await tester.tap(find.text('Bloqueados'));
      await tester.pumpAndSettle();
      expect(find.text('Ningún centro con eso.'), findsOneWidget);

      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      expect(find.text('4 centros'), findsOneWidget);
    });

    testWidgets('se busca por nombre o por el correo de quien lo lleva', (
      tester,
    ) async {
      await open(
        tester,
        FakeCentersGateway(rows: [_lumiere, _patio, _dermalis, _nova]),
      );
      final search = field(
        'Buscar por nombre o por el correo de quien lo lleva',
      );

      await tester.enterText(search, 'dermalis.test');
      // Espera a que se deje de escribir.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Clínica Dermalis'), findsOneWidget);
      expect(find.text('Spa Nova'), findsNothing);
      expect(find.text('1 centro'), findsOneWidget);

      // La búsqueda se queda dentro del estado elegido.
      await tester.tap(find.text('Activos'));
      await tester.pumpAndSettle();
      expect(find.text('Ningún centro con eso.'), findsOneWidget);
    });

    testWidgets('«Ver más» trae las altas más antiguas', (tester) async {
      await open(
        tester,
        FakeCentersGateway(
          rows: [_lumiere, _patio, _dermalis, _nova],
          pageSize: 3,
        ),
      );
      expect(find.text('Spa Nova'), findsNothing);

      await tester.tap(find.text('Ver más'));
      await tester.pumpAndSettle();

      expect(find.text('Estética Lumière'), findsOneWidget);
      expect(find.text('Spa Nova'), findsOneWidget);
      expect(find.text('Ver más'), findsNothing);
      expect(find.text('4 centros'), findsOneWidget);
    });

    testWidgets('si no se puede cargar, se dice y se reintenta', (
      tester,
    ) async {
      final gateway = FakeCentersGateway(
        rows: [_lumiere],
      )..searchFailure = const CentersFailure(CentersFailureReason.unreachable);
      await open(tester, gateway);

      expect(
        find.text(
          'No hay conexión con el servidor. Comprueba la red y vuelve a intentarlo.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Estética Lumière'), findsOneWidget);
    });

    testWidgets('sin ningún centro todavía, se dice', (tester) async {
      await open(tester, FakeCentersGateway());

      expect(find.text('Todavía no hay ningún centro.'), findsOneWidget);
    });
  });

  group('nuevo centro', () {
    testWidgets('no se puede dar de alta hasta tener lo mínimo', (
      tester,
    ) async {
      await open(tester, FakeCentersGateway());
      await openNew(tester);
      expect(canCreate(tester), isFalse);

      await fillNew(tester);
      // Falta el país.
      expect(canCreate(tester), isFalse);

      await tester.tap(find.text('Perú · PEN'));
      await tester.pumpAndSettle();
      expect(canCreate(tester), isTrue);

      await tester.enterText(field('Correo'), 'paula@coral');
      await tester.pumpAndSettle();
      expect(canCreate(tester), isFalse);
    });

    testWidgets('el alta crea el centro, lo enseña y dice a quién se invita', (
      tester,
    ) async {
      final gateway = FakeCentersGateway(rows: [_patio]);
      await open(tester, gateway);
      await openNew(tester);
      await fillNew(tester, country: 'España · EUR');
      await create(tester);

      final created = gateway.created.single;
      expect(created.tradeName, 'Uñas Coral');
      expect(created.countryCode, 'ES');
      expect(created.ownerName, 'Paula Vega');
      expect(created.ownerEmail, 'paula@coral.test');
      expect(created.trialEndsOn, isNull);
      expect(createButton(), findsNothing);
      expect(
        find.text(
          'Centro dado de alta. A paula@coral.test le llega la invitación para entrar.',
        ),
        findsOneWidget,
      );
      expect(find.text('Uñas Coral'), findsOneWidget);
      expect(find.text('2 centros'), findsOneWidget);
    });

    testWidgets('con un solo país no hay que elegirlo', (tester) async {
      final gateway = FakeCentersGateway(availableCountries: const [peru]);
      await open(tester, gateway);
      await openNew(tester);
      await fillNew(tester);

      expect(canCreate(tester), isTrue);
      await create(tester);
      expect(gateway.created.single.countryCode, 'PE');
    });

    testWidgets('la prueba dura lo de siempre, salvo que se le ponga fecha', (
      tester,
    ) async {
      final gateway = FakeCentersGateway(availableCountries: const [peru]);
      await open(tester, gateway);
      await openNew(tester);
      await fillNew(tester);
      expect(find.text('Los días de prueba de siempre'), findsOneWidget);

      await tester.tap(find.text('Poner una fecha'));
      await tester.pumpAndSettle();
      expect(find.text('Hasta el 15 de enero de 2027'), findsOneWidget);

      await tester.tap(find.text('Quitarla'));
      await tester.pumpAndSettle();
      expect(find.text('Los días de prueba de siempre'), findsOneWidget);

      await tester.tap(find.text('Poner una fecha'));
      await tester.pumpAndSettle();
      await create(tester);
      expect(gateway.created.single.trialEndsOn, DateTime(2027, 1, 15));
    });

    testWidgets(
      'si el correo ya administra otro centro, no se crea y se dice',
      (tester) async {
        final gateway = FakeCentersGateway(availableCountries: const [peru])
          ..createFailure = const CentersFailure(
            CentersFailureReason.emailTaken,
          );
        await open(tester, gateway);
        await openNew(tester);
        await fillNew(tester);
        await create(tester);

        expect(
          find.text(
            'Ese correo ya es el de quien administra otro centro. Usa otro correo.',
          ),
          findsOneWidget,
        );
        // Sigue abierto, con lo escrito, para corregir el correo.
        expect(find.text('Uñas Coral'), findsOneWidget);
        expect(canCreate(tester), isTrue);
        expect(gateway.created, isEmpty);
      },
    );

    testWidgets('«Cancelar» lo cierra sin dar de alta nada', (tester) async {
      final gateway = FakeCentersGateway(availableCountries: const [peru]);
      await open(tester, gateway);
      await openNew(tester);
      await fillNew(tester);

      await tester.ensureVisible(find.text('Cancelar'));
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(createButton(), findsNothing);
      expect(gateway.created, isEmpty);
    });
  });
}
