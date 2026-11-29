import 'package:embed_backoffice/features/offering/application/offering_ports.dart';
import 'package:embed_backoffice/features/offering/domain/model/base_catalog.dart';
import 'package:embed_backoffice/features/offering/domain/model/center_type.dart';
import 'package:embed_backoffice/features/offering/domain/model/offer_country.dart';
import 'package:embed_backoffice/features/offering/domain/model/offering_failure.dart';
import 'package:embed_backoffice/features/offering/presentation/base_catalog_screen.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/fake_base_catalogs_gateway.dart';
import '../../support/fake_offering.dart';
import '../../support/panel_harness.dart';

CatalogService _service(String name, int? minutes) =>
    CatalogService(name: name, minutes: minutes);

BaseCatalog _catalog(
  List<CatalogCategory> categories, {
  String type = 'AESTHETIC',
  bool active = true,
}) => BaseCatalog(centerType: type, categories: categories, active: active);

final _aesthetic = _catalog([
  CatalogCategory(
    name: 'Faciales',
    services: [
      _service('Limpieza facial profunda', 60),
      _service('Hidratación facial', 45),
      _service('Peeling suave', 45),
    ],
  ),
  CatalogCategory(
    name: 'Depilación',
    services: [_service('Depilación con cera: axilas', 15)],
  ),
]);

/// El catálogo como una lista de «categoría / servicio / minutos», para compararlo.
List<String> _flat(BaseCatalog? catalog) => [
  for (final category in catalog?.categories ?? const <CatalogCategory>[])
    for (final service in category.services)
      '${category.name} / ${service.name} / ${service.minutes}',
];

void main() {
  group('lo que se guarda de un catálogo', () {
    test('las filas en blanco y las categorías vacías no cuentan', () {
      final catalog = _catalog([
        CatalogCategory(
          name: ' Faciales ',
          services: [_service(' Limpieza ', 60), _service('  ', null)],
        ),
        CatalogCategory(name: 'Sin nada', services: [_service('', null)]),
      ]);

      expect(catalog.problem, isNull);
      expect(_flat(catalog.cleaned), ['Faciales / Limpieza / 60']);
      expect(catalog.cleaned.serviceCount, 1);
    });

    test('cada servicio y cada categoría necesitan su nombre', () {
      expect(
        _catalog([
          CatalogCategory(name: 'Faciales', services: [_service('', 30)]),
        ]).problem,
        CatalogProblem.missingName,
      );
      expect(
        _catalog([
          CatalogCategory(name: ' ', services: [_service('Limpieza', 30)]),
        ]).problem,
        CatalogProblem.missingName,
      );
    });

    test('cada servicio necesita una duración de 1 a 1440 minutos', () {
      CatalogProblem? with_(int? minutes) => _catalog([
        CatalogCategory(
          name: 'Faciales',
          services: [_service('Limpieza', minutes)],
        ),
      ]).problem;

      expect(with_(null), CatalogProblem.badDuration);
      expect(with_(0), CatalogProblem.badDuration);
      expect(with_(1441), CatalogProblem.badDuration);
      expect(with_(1), isNull);
      expect(with_(1440), isNull);
    });

    test('no se repite un servicio en su categoría, ni una categoría', () {
      expect(
        _catalog([
          CatalogCategory(
            name: 'Faciales',
            services: [_service('Limpieza', 60), _service(' limpieza', 30)],
          ),
        ]).problem,
        CatalogProblem.repeatedService,
      );
      // El mismo servicio en otra categoría sí vale.
      expect(
        _catalog([
          CatalogCategory(name: 'Faciales', services: [_service('Masaje', 30)]),
          CatalogCategory(
            name: 'Corporales',
            services: [_service('Masaje', 60)],
          ),
        ]).problem,
        isNull,
      );
      expect(
        _catalog([
          CatalogCategory(
            name: 'Faciales',
            services: [_service('Limpieza', 60)],
          ),
          CatalogCategory(
            name: 'FACIALES',
            services: [_service('Peeling', 45)],
          ),
        ]).problem,
        CatalogProblem.repeatedCategory,
      );
    });
  });

  group('la pantalla', () {
    setUpAll(loadPanelFonts);

    late FakeBaseCatalogsGateway gateway;

    Future<void> open(
      WidgetTester tester, {
      List<OfferCountry> countries = const [
        OfferCountry(code: 'PE', name: 'Perú'),
      ],
    }) async {
      useDesktopScreen(tester);
      gateway = FakeBaseCatalogsGateway(
        availableCountries: countries,
        catalogs: {
          'PE': [
            _aesthetic,
            _catalog(
              [
                CatalogCategory(
                  name: 'Corte',
                  services: [_service('Corte de dama', 45)],
                ),
              ],
              type: 'HAIR',
              active: false,
            ),
            _catalog([
              CatalogCategory(
                name: 'Masajes',
                services: [_service('Masaje relajante', 60)],
              ),
            ], type: 'SPA'),
          ],
        },
      );
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [
            baseCatalogsGatewayProvider.overrideWithValue(gateway),
            centerTypesGatewayProvider.overrideWithValue(
              FakeCenterTypesGateway({
                'AESTHETIC': const CenterTypeData(name: 'Estética'),
                'MEDICAL': const CenterTypeData(name: 'Medicina estética'),
                'HAIR': const CenterTypeData(name: 'Peluquería y barbería'),
                'SPA': const CenterTypeData(name: 'Spa', active: false),
                'NAILS': const CenterTypeData(name: 'Uñas', active: false),
              }),
            ),
          ],
          child: inPanel(const BaseCatalogScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Finder saveButton() => find.widgetWithText(FilledButton, 'Guardar');

    bool canSave(WidgetTester tester) =>
        tester.widget<FilledButton>(saveButton()).onPressed != null;

    /// El campo que tiene escrito eso.
    Finder written(String text) => find.widgetWithText(TextField, text);

    /// La fila del servicio que tiene escrito eso.
    Finder serviceRow(String name) =>
        find.ancestor(of: written(name), matching: find.byType(Row)).first;

    Finder inRow(String name, String tooltip) => find.descendant(
      of: serviceRow(name),
      matching: find.byTooltip(tooltip),
    );

    testWidgets('cada tipo dice lo que tiene su catálogo, y el que no tiene', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('4 servicios en 2 categorías'), findsOneWidget);
      expect(find.text('1 servicio en 1 categoría'), findsNWidgets(2));
      StatusTone toneOf(String label) =>
          tester.widget<StatusTag>(find.widgetWithText(StatusTag, label)).tone;
      expect(toneOf('Sin catálogo'), StatusTone.attention);
      expect(
        find.text('A un centro así no se le propone nada'),
        findsOneWidget,
      );
      expect(toneOf('No se ofrece'), StatusTone.inactive);
      // Un tipo retirado sale solo si tiene catálogo.
      expect(find.text('Spa'), findsOneWidget);
      expect(toneOf('Retirado'), StatusTone.inactive);
      expect(find.text('Uñas'), findsNothing);
      // Con un solo país no se pregunta.
      expect(find.text('Perú'), findsNothing);
    });

    testWidgets('con más de un país se elige de cuál', (tester) async {
      await open(
        tester,
        countries: const [
          OfferCountry(code: 'PE', name: 'Perú'),
          OfferCountry(code: 'ES', name: 'España'),
        ],
      );
      expect(find.text('4 servicios en 2 categorías'), findsOneWidget);

      await tap(tester, find.text('España'));

      // Allí nadie tiene catálogo todavía, y los retirados sin él no salen.
      expect(find.text('Sin catálogo'), findsNWidgets(3));
      expect(find.text('Spa'), findsNothing);
    });

    testWidgets('se escribe en sus filas y «Guardar» lo sustituye entero', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, find.text('Estética'));
      expect(
        find.text(
          'Perú · Lo que se le propone a un centro de este tipo. Sin precios: los pone cada centro.',
        ),
        findsOneWidget,
      );
      // Sin tocar nada no hay nada que guardar.
      expect(canSave(tester), isFalse);

      await tester.enterText(
        written('Hidratación facial'),
        'Hidratación profunda',
      );
      await tester.enterText(
        find.descendant(
          of: serviceRow('Hidratación profunda'),
          matching: find.widgetWithText(TextField, '45'),
        ),
        '50',
      );
      await tester.pump();
      await tap(tester, inRow('Peeling suave', 'Quitar el servicio'));
      await tap(tester, inRow('Hidratación profunda', 'Subir'));
      await tap(tester, saveButton());

      expect(_flat(gateway.of('PE', 'AESTHETIC')), [
        'Faciales / Hidratación profunda / 50',
        'Faciales / Limpieza facial profunda / 60',
        'Depilación / Depilación con cera: axilas / 15',
      ]);
      // El nombre con el que lo guarda el servidor es el de su tipo.
      expect(gateway.savedNames, {'AESTHETIC': 'Estética'});
      // Se vuelve a la lista, que ya lo cuenta.
      expect(find.text('3 servicios en 2 categorías'), findsOneWidget);
    });

    testWidgets('se añaden servicios y categorías, y se cambian de orden', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Estética'));

      await tap(tester, find.text('Añadir servicio').last);
      await tester.enterText(
        find.widgetWithText(TextField, 'Servicio').last,
        'Cejas',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Minutos').last,
        '20',
      );
      await tap(
        tester,
        find.widgetWithText(OutlinedButton, 'Añadir categoría'),
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Categoría').last,
        'Manos',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Servicio').last,
        'Manicura',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Minutos').last,
        '40',
      );
      await tester.pump();
      // La categoría nueva sube por delante de la depilación.
      await tap(
        tester,
        find
            .descendant(
              of: find
                  .ancestor(of: written('Manos'), matching: find.byType(Row))
                  .first,
              matching: find.byTooltip('Subir'),
            )
            .first,
      );
      await tap(tester, saveButton());

      expect(_flat(gateway.of('PE', 'AESTHETIC')), [
        'Faciales / Limpieza facial profunda / 60',
        'Faciales / Hidratación facial / 45',
        'Faciales / Peeling suave / 45',
        'Manos / Manicura / 40',
        'Depilación / Depilación con cera: axilas / 15',
        'Depilación / Cejas / 20',
      ]);
    });

    testWidgets('mientras falte algo no se guarda, y se dice qué', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Estética'));

      await tester.enterText(written('Hidratación facial'), '');
      await tester.pump();
      expect(
        find.text('Falta el nombre de un servicio o de una categoría.'),
        findsOneWidget,
      );
      expect(canSave(tester), isFalse);

      // El campo que se ha quedado vacío.
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) => widget is TextField && widget.controller?.text == '',
        ),
        'Limpieza facial profunda',
      );
      await tester.pump();
      expect(
        find.text('Hay un servicio repetido en una categoría.'),
        findsOneWidget,
      );

      await tester.enterText(
        written('Limpieza facial profunda').last,
        'Radiofrecuencia',
      );
      await tester.enterText(
        find.descendant(
          of: serviceRow('Radiofrecuencia'),
          matching: find.widgetWithText(TextField, '45'),
        ),
        '',
      );
      await tester.pump();
      expect(
        find.text('Cada servicio necesita su duración, de 1 a 1440 minutos.'),
        findsOneWidget,
      );
      expect(canSave(tester), isFalse);
      expect(_flat(gateway.of('PE', 'AESTHETIC')), _flat(_aesthetic));
    });

    testWidgets(
      'un tipo sin catálogo empieza en blanco, y vacío no se guarda',
      (tester) async {
        await open(tester);

        await tap(tester, find.text('Medicina estética'));
        await tester.enterText(
          find.widgetWithText(TextField, 'Categoría'),
          'Inyectables',
        );
        await tester.pump();
        // Una categoría sin servicios no es nada todavía.
        expect(canSave(tester), isFalse);

        await tester.enterText(
          find.widgetWithText(TextField, 'Servicio'),
          'Toxina botulínica',
        );
        await tester.enterText(find.widgetWithText(TextField, 'Minutos'), '30');
        await tester.pump();
        await tap(tester, saveButton());

        expect(_flat(gateway.of('PE', 'MEDICAL')), [
          'Inyectables / Toxina botulínica / 30',
        ]);
        expect(gateway.of('PE', 'MEDICAL')!.active, isTrue);
        expect(gateway.savedNames, {'MEDICAL': 'Medicina estética'});
      },
    );

    testWidgets('dejar de ofrecerlo también se guarda', (tester) async {
      await open(tester);
      await tap(tester, find.text('Estética'));

      await tap(tester, find.byType(Switch));
      await tap(tester, saveButton());

      expect(gateway.of('PE', 'AESTHETIC')!.active, isFalse);
      expect(_flat(gateway.of('PE', 'AESTHETIC')), _flat(_aesthetic));
      expect(find.text('No se ofrece'), findsNWidgets(2));
    });

    testWidgets('al salir con cambios sin guardar se pregunta antes', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Estética'));
      final back = find.widgetWithText(TextButton, 'Catálogo base');

      await tester.enterText(written('Peeling suave'), 'Peeling químico');
      await tester.pump();
      await tap(tester, back);
      expect(find.text('Hay cambios sin guardar.'), findsOneWidget);

      await tap(tester, find.text('Seguir editando'));
      expect(find.text('Hay cambios sin guardar.'), findsNothing);
      expect(written('Peeling químico'), findsOneWidget);

      await tap(tester, back);
      await tap(tester, find.text('Salir sin guardar'));
      expect(find.text('4 servicios en 2 categorías'), findsOneWidget);
      expect(_flat(gateway.of('PE', 'AESTHETIC')), _flat(_aesthetic));

      // Sin cambios se sale sin preguntar.
      await tap(tester, find.text('Estética'));
      await tap(tester, back);
      expect(find.text('4 servicios en 2 categorías'), findsOneWidget);
    });

    testWidgets('si no se guarda, se dice y lo escrito sigue ahí', (
      tester,
    ) async {
      await open(tester);
      gateway.saveFailure = const OfferingFailure(
        OfferingFailureReason.unreachable,
      );
      await tap(tester, find.text('Estética'));

      await tester.enterText(written('Peeling suave'), 'Peeling químico');
      await tester.pump();
      await tap(tester, saveButton());

      expect(
        find.text(
          'No hay conexión con el servidor. Comprueba la red y vuelve a intentarlo.',
        ),
        findsOneWidget,
      );
      expect(written('Peeling químico'), findsOneWidget);
      expect(canSave(tester), isTrue);
    });
  });
}
