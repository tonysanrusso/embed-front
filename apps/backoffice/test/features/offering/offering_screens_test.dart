import 'package:embed_backoffice/features/offering/application/offering_ports.dart';
import 'package:embed_backoffice/features/offering/domain/model/center_type.dart';
import 'package:embed_backoffice/features/offering/domain/model/client_term.dart';
import 'package:embed_backoffice/features/offering/domain/model/offering_failure.dart';
import 'package:embed_backoffice/features/offering/presentation/center_types_screen.dart';
import 'package:embed_backoffice/features/offering/presentation/vocabulary_screen.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/fake_offering.dart';
import '../../support/panel_harness.dart';

const _both = {OfferedModule.clinicalRecord, OfferedModule.clinicalPhotos};

void main() {
  setUpAll(loadPanelFonts);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  Finder saveButton() => find.widgetWithText(FilledButton, 'Guardar');

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(saveButton()).onPressed != null;

  /// La fila de la lista que lleva ese texto.
  Finder rowOf(String text) =>
      find.ancestor(of: find.text(text), matching: find.byType(InkWell)).first;

  /// La flecha de subir o de bajar de esa fila.
  Finder arrow(String text, {required bool up}) => find.descendant(
    of: rowOf(text),
    matching: find.byTooltip(up ? 'Subir' : 'Bajar'),
  );

  bool arrowWorks(WidgetTester tester, String text, {required bool up}) =>
      tester
          .widget<IconButton>(
            find.ancestor(
              of: arrow(text, up: up),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed !=
      null;

  /// De arriba abajo, en qué orden salen esos textos.
  List<String> inOrder(WidgetTester tester, List<String> texts) =>
      [...texts]..sort(
        (a, b) => tester
            .getTopLeft(find.text(a))
            .dy
            .compareTo(tester.getTopLeft(find.text(b)).dy),
      );

  group('tipos de centro', () {
    late FakeCenterTypesGateway gateway;

    Future<void> open(WidgetTester tester) async {
      useDesktopScreen(tester);
      gateway = FakeCenterTypesGateway({
        'AESTHETIC': const CenterTypeData(name: 'Estética', modules: _both),
        'MEDICAL': const CenterTypeData(
          name: 'Medicina estética',
          modules: {OfferedModule.clinicalRecord},
        ),
        'HAIR': const CenterTypeData(name: 'Peluquería y barbería'),
        'SPA': const CenterTypeData(name: 'Spa', active: false),
      });
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [centerTypesGatewayProvider.overrideWithValue(gateway)],
          child: inPanel(const CenterTypesScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('cada tipo dice qué propone, y el retirado sale apagado', (
      tester,
    ) async {
      await open(tester);

      expect(
        find.text('Propone ficha clínica y fotos clínicas'),
        findsOneWidget,
      );
      expect(find.text('Propone ficha clínica'), findsOneWidget);
      expect(find.text('No propone ningún módulo'), findsNWidgets(2));
      expect(
        tester
            .widget<StatusTag>(find.widgetWithText(StatusTag, 'Retirado'))
            .tone,
        StatusTone.inactive,
      );
      expect(
        tester.widget<Text>(find.text('Spa')).style?.color,
        AppColors.inkMuted,
      );
      expect(inOrder(tester, ['Spa', 'Estética', 'Peluquería y barbería']), [
        'Estética',
        'Peluquería y barbería',
        'Spa',
      ]);
    });

    testWidgets('las flechas cambian el orden, tocando solo lo que se mueve', (
      tester,
    ) async {
      await open(tester);
      // El primero no sube y el último no baja.
      expect(arrowWorks(tester, 'Estética', up: true), isFalse);
      expect(arrowWorks(tester, 'Spa', up: false), isFalse);

      await tap(tester, arrow('Peluquería y barbería', up: true));

      expect(gateway.codes, ['AESTHETIC', 'HAIR', 'MEDICAL', 'SPA']);
      expect(gateway.store.saves, [('HAIR', 2), ('MEDICAL', 3)]);
      expect(inOrder(tester, ['Medicina estética', 'Peluquería y barbería']), [
        'Peluquería y barbería',
        'Medicina estética',
      ]);
      // Al moverlo no se le cambia nada más.
      expect(gateway.of('MEDICAL').modules, {OfferedModule.clinicalRecord});

      await tap(tester, arrow('Estética', up: false));
      expect(gateway.codes, ['HAIR', 'AESTHETIC', 'MEDICAL', 'SPA']);
    });

    testWidgets('si el orden se queda a medias, se dice y sale lo que hay', (
      tester,
    ) async {
      await open(tester);
      gateway.store
        ..saveFailure = const OfferingFailure(OfferingFailureReason.unexpected)
        ..savesBeforeFailure = 1;

      await tap(tester, arrow('Peluquería y barbería', up: true));

      expect(find.text('No se ha podido cambiar el orden.'), findsOneWidget);
      // El primero de los dos cambios sí llegó: la lista es la del servidor.
      expect(gateway.store.saves, [('HAIR', 2)]);
      expect(find.text('Peluquería y barbería'), findsOneWidget);
    });

    testWidgets('uno nuevo solo pide el nombre, y queda el último', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, find.widgetWithText(FilledButton, 'Nuevo tipo'));
      expect(canSave(tester), isFalse);

      await tester.enterText(field('Nombre'), ' Uñas y pestañas ');
      await tester.pump();
      await tap(
        tester,
        find.byKey(const ValueKey(OfferedModule.clinicalPhotos)),
      );
      // Fotos sin ficha: no se impide, pero se dice que así no tienen efecto.
      expect(
        find.textContaining('no tienen efecto en un centro sin ficha clínica'),
        findsOneWidget,
      );
      await tap(tester, saveButton());

      // El código sale del nombre y no se pide.
      expect(gateway.codes.last, 'UNAS_Y_PESTANAS');
      expect(gateway.store.saves.last, ('UNAS_Y_PESTANAS', null));
      expect(gateway.of('UNAS_Y_PESTANAS').modules, {
        OfferedModule.clinicalPhotos,
      });
      expect(gateway.of('UNAS_Y_PESTANAS').active, isTrue);
      expect(saveButton(), findsNothing);
      expect(find.text('Propone fotos clínicas'), findsOneWidget);
    });

    testWidgets('si tras guardar no llega la lista, no se guarda dos veces', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.widgetWithText(FilledButton, 'Nuevo tipo'));
      await tester.enterText(field('Nombre'), 'Uñas');
      await tester.pump();
      // Se guarda, y es la lista la que no vuelve.
      gateway.store.listFailure = const OfferingFailure(
        OfferingFailureReason.unreachable,
      );
      await tap(tester, saveButton());

      // El alta se cierra como hecha, sin nada que repetir.
      expect(saveButton(), findsNothing);
      expect(gateway.store.saves, [('UNAS', null)]);
      // Y la lista dice que no ha llegado, en vez de enseñar la de antes.
      expect(find.text('Estética'), findsNothing);

      gateway.store.listFailure = null;
      await tap(tester, find.widgetWithText(TextButton, 'Reintentar'));
      expect(find.text('Uñas'), findsOneWidget);
    });

    testWidgets('uno nuevo no pisa a otro aunque su código coincidiera', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, find.widgetWithText(FilledButton, 'Nuevo tipo'));
      // De «Hair» saldría HAIR, que es el código de la peluquería.
      await tester.enterText(field('Nombre'), 'Hair');
      await tester.pump();
      await tap(tester, saveButton());

      expect(gateway.codes, contains('HAIR_2'));
      expect(gateway.of('HAIR').name, 'Peluquería y barbería');
    });

    testWidgets(
      'se cambia tocando su fila: nombre, lo que propone y si se ofrece',
      (tester) async {
        await open(tester);

        await tap(tester, find.text('Medicina estética'));
        await tester.enterText(field('Nombre'), 'Medicina y cirugía estética');
        await tester.pump();
        await tap(
          tester,
          find.byKey(const ValueKey(OfferedModule.clinicalPhotos)),
        );
        await tap(tester, find.byType(Switch));
        await tap(tester, saveButton());

        final saved = gateway.of('MEDICAL');
        expect(saved.name, 'Medicina y cirugía estética');
        expect(saved.modules, _both);
        expect(saved.active, isFalse);
        // Sigue en su sitio.
        expect(gateway.codes, ['AESTHETIC', 'MEDICAL', 'HAIR', 'SPA']);
        expect(find.text('Retirado'), findsNWidgets(2));
      },
    );

    testWidgets('no puede haber dos con el mismo nombre', (tester) async {
      await open(tester);

      await tap(tester, find.text('Spa'));
      await tester.enterText(field('Nombre'), 'estética');
      await tester.pump();
      await tap(tester, saveButton());

      expect(
        find.text('Ya hay un tipo de centro con ese nombre.'),
        findsOneWidget,
      );
      expect(gateway.of('SPA').name, 'Spa');
      // Sigue abierto, para poner otro.
      expect(saveButton(), findsOneWidget);
    });

    testWidgets('si la lista no carga, se dice y se puede reintentar', (
      tester,
    ) async {
      useDesktopScreen(tester);
      gateway =
          FakeCenterTypesGateway({
              'AESTHETIC': const CenterTypeData(name: 'Estética'),
            })
            ..store.listFailure = const OfferingFailure(
              OfferingFailureReason.unreachable,
            );
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [centerTypesGatewayProvider.overrideWithValue(gateway)],
          child: inPanel(const CenterTypesScreen()),
        ),
      );
      // El proveedor reintenta solo: no se espera a que se quede quieto.
      await tester.pump();
      await tester.pump();

      expect(find.text('No se ha podido cargar la lista.'), findsOneWidget);
      // Sin la lista no se da de alta nada: no se sabría qué códigos hay.
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Nuevo tipo'),
            )
            .onPressed,
        isNull,
      );

      gateway.store.listFailure = null;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Estética'), findsOneWidget);
    });
  });

  group('vocabulario', () {
    late FakeClientTermsGateway gateway;

    Future<void> open(WidgetTester tester) async {
      useDesktopScreen(tester);
      gateway = FakeClientTermsGateway({
        'CLIENTE': const ClientTermData(
          singular: 'cliente',
          plural: 'clientes',
          feminine: false,
        ),
        'CLIENTA': const ClientTermData(
          singular: 'clienta',
          plural: 'clientas',
          feminine: true,
        ),
        'PACIENTE': const ClientTermData(
          singular: 'paciente',
          plural: 'pacientes',
          feminine: false,
          active: false,
        ),
      });
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [clientTermsGatewayProvider.overrideWithValue(gateway)],
          child: inPanel(const VocabularyScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('cada término con su plural y cómo concuerda', (tester) async {
      await open(tester);

      expect(find.text('clienta · clientas'), findsOneWidget);
      expect(find.text('la clienta'), findsOneWidget);
      expect(find.text('el cliente'), findsOneWidget);
      expect(find.text('el paciente'), findsOneWidget);
      expect(find.text('Retirado'), findsOneWidget);
    });

    testWidgets('las flechas cambian el orden en que se ofrecen', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, arrow('clienta · clientas', up: true));

      expect(gateway.codes, ['CLIENTA', 'CLIENTE', 'PACIENTE']);
      expect(gateway.store.saves, [('CLIENTA', 1), ('CLIENTE', 2)]);
    });

    testWidgets('al dar de alta uno se ve cómo va a escribir la app con él', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, find.widgetWithText(FilledButton, 'Nuevo término'));
      await tester.enterText(field('Singular, en minúsculas'), ' Huésped ');
      await tester.enterText(field('Plural, en minúsculas'), 'Huéspedes');
      await tester.pump();
      // Falta decir cómo concuerda: ni se ve cómo quedará ni se guarda.
      expect(find.text('ASÍ ESCRIBIRÁ LA APP'), findsNothing);
      expect(canSave(tester), isFalse);

      await tap(tester, find.text('la · una · nueva'));
      expect(
        find.text(
          'la huésped · las huéspedes · una huésped · Nueva huésped · ninguna huésped',
        ),
        findsOneWidget,
      );

      await tap(tester, find.text('el · un · nuevo'));
      expect(
        find.text(
          'el huésped · los huéspedes · un huésped · Nuevo huésped · ningún huésped',
        ),
        findsOneWidget,
      );
      await tap(tester, saveButton());

      expect(gateway.codes.last, 'HUESPED');
      final saved = gateway.of('HUESPED');
      expect(saved.singular, 'huésped');
      expect(saved.plural, 'huéspedes');
      expect(saved.feminine, isFalse);
      expect(find.text('huésped · huéspedes'), findsOneWidget);
    });

    testWidgets('se cambia tocando su fila, y se puede volver a ofrecer', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, find.text('paciente · pacientes'));
      // Ya se sabe cómo concuerda: se ve cómo escribe.
      expect(find.textContaining('ningún paciente'), findsOneWidget);
      await tap(tester, find.text('la · una · nueva'));
      await tap(tester, find.byType(Switch));
      await tap(tester, saveButton());

      final saved = gateway.of('PACIENTE');
      expect(saved.feminine, isTrue);
      expect(saved.active, isTrue);
      expect(find.text('la paciente'), findsOneWidget);
      expect(find.text('Retirado'), findsNothing);
    });

    testWidgets('no puede haber dos con el mismo singular', (tester) async {
      await open(tester);

      await tap(tester, find.widgetWithText(FilledButton, 'Nuevo término'));
      await tester.enterText(field('Singular, en minúsculas'), 'Clienta');
      await tester.enterText(field('Plural, en minúsculas'), 'clientas');
      await tester.pump();
      await tap(tester, find.text('la · una · nueva'));
      await tap(tester, saveButton());

      expect(find.text('Ya hay un término con ese singular.'), findsOneWidget);
      expect(gateway.codes, ['CLIENTE', 'CLIENTA', 'PACIENTE']);
    });
  });
}
