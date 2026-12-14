import 'package:embed_staff/core/ui/pdf/pdf_view.dart';
import 'package:embed_staff/core/ui/client_words.dart';
import 'package:embed_staff/features/clients/application/client_search_controller.dart';
import 'package:embed_staff/features/clients/application/clients_ports.dart';
import 'package:embed_staff/features/clients/domain/model/client_attendance.dart';
import 'package:embed_staff/features/clients/domain/model/client_authorization.dart';
import 'package:embed_staff/features/clients/domain/model/client_list_item.dart';
import 'package:embed_staff/features/clients/domain/model/clients_failure.dart';
import 'package:embed_staff/features/clients/domain/model/clients_viewer.dart';
import 'package:embed_staff/features/clients/domain/model/clinical_record.dart';
import 'package:embed_staff/features/clients/presentation/client_merge_view.dart';
import 'package:embed_staff/features/clients/presentation/client_tags_view.dart';
import 'package:embed_staff/features/clients/presentation/clients_screen.dart';
import 'package:embed_staff/features/clients/presentation/widgets/client_attendance_block.dart';
import 'package:embed_staff/features/clients/presentation/widgets/client_clinical_view.dart';
import 'package:embed_staff/features/clients/presentation/widgets/client_record_view.dart';
import 'package:embed_staff/features/clients/presentation/widgets/client_visit_view.dart';
import 'package:embed_staff/features/clients/presentation/widgets/client_visits_block.dart';
import 'package:embed_staff/features/clients/presentation/widgets/tag_color.dart';
import 'package:embed_staff/core/ui/widgets/tag_chips.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import 'support/clients_fakes.dart';

/// Las clientas: buscarlas y abrir su ficha, con un servidor de mentira.
void main() {
  setUpAll(loadAppFonts);

  late FakeClientsGateway gateway;

  /// Las veces que se ha pedido ir a la copia de los datos.
  var seenExports = 0;

  /// Las fichas desde las que se ha pedido reservar una cita.
  final booked = <String>[];

  group('la búsqueda', () {
    late ProviderContainer container;

    /// Deja que termine lo que el controlador tenga pedido.
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    setUp(() {
      gateway = FakeClientsGateway();
      container = ProviderContainer(
        retry: noRetry,
        overrides: [
          clientsGatewayProvider.overrideWithValue(gateway),
          // El motor de PDF es nativo: aquí basta con saber que se le ha pedido pintar.
          pdfViewProvider.overrideWithValue(
            (bytes) => const Text('PDF de mentira'),
          ),
        ],
      );
      addTearDown(container.dispose);
      // Alguien la está mirando: no se descarta entre una petición y la siguiente.
      container.listen(clientSearchControllerProvider, (_, _) {});
    });

    ClientSearchController controller() =>
        container.read(clientSearchControllerProvider.notifier);

    test('sin escribir nada salen todas, por tramos', () async {
      await settle();
      var state = container.read(clientSearchControllerProvider);
      expect(state.items.map((client) => client.id), ['ana', 'camila']);
      expect(state.total, 5);
      expect(state.hasMore, isTrue);

      await controller().loadMore();
      await controller().loadMore();
      state = container.read(clientSearchControllerProvider);
      expect(state.items, hasLength(5));
      expect(state.hasMore, isFalse);
      expect(gateway.searches.map((search) => search.page), [0, 1, 2]);

      // No queda nada que traer: no se pregunta más.
      await controller().loadMore();
      expect(gateway.searches, hasLength(3));
    });

    test('buscar empieza de nuevo por el primer tramo', () async {
      await settle();
      await controller().loadMore();

      await controller().search('  paredes ');
      final state = container.read(clientSearchControllerProvider);
      expect(state.text, 'paredes');
      expect(state.items.map((client) => client.id), ['camila', 'mariana']);
      expect(state.total, 3);

      await controller().loadMore();
      expect(gateway.searches.last, (text: 'paredes', page: 1));
      expect(
        container.read(clientSearchControllerProvider).items.last.id,
        'rocio',
      );
    });

    test(
      'si falla traer más, lo ya traído se conserva y se reintenta',
      () async {
        await settle();
        gateway.failure = const ClientsFailure(
          ClientsFailureReason.unreachable,
        );
        await controller().loadMore();

        var state = container.read(clientSearchControllerProvider);
        expect(state.failure?.reason, ClientsFailureReason.unreachable);
        expect(state.items, hasLength(2));

        await controller().retry();
        state = container.read(clientSearchControllerProvider);
        expect(state.failure, isNull);
        expect(state.items, hasLength(4));
      },
    );
  });

  group('la pantalla', () {
    Future<void> pumpClients(
      WidgetTester tester, {
      bool clinicalPermission = true,
      bool frontDesk = true,
      bool admin = false,
      ClientNoun noun = clientas,
      bool clinicalRecord = true,
      bool clinicalPhotos = true,
      void Function(FakeClientsGateway gateway)? setup,
    }) async {
      useTabletScreen(tester);
      gateway = FakeClientsGateway();
      setup?.call(gateway);
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [
            clientsGatewayProvider.overrideWithValue(gateway),
            // El motor de PDF es nativo: aquí basta con saber que se le ha pedido pintar.
            pdfViewProvider.overrideWithValue(
              (bytes) => const Text('PDF de mentira'),
            ),
          ],
          child: inApp(
            ClientsScreen(
              viewer: ClientsViewer(
                frontDesk: frontDesk,
                admin: admin,
                clinicalPermission: clinicalPermission,
                clinicalRecord: clinicalRecord,
                clinicalPhotos: clinicalPhotos,
                currency: 'PEN',
              ),
              onSeeExports: () => seenExports++,
              onBook: (profile) => booked.add(profile.id),
            ),
            noun: noun,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      // No se busca por cada letra: se espera a que deje de escribir.
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'se busca al dejar de escribir y avisa de a quién le faltan datos',
      (tester) async {
        await pumpClients(tester);
        expect(find.text('5 CLIENTAS'), findsOneWidget);
        expect(find.text('Ana Torres'), findsOneWidget);
        expect(find.text('Ver más'), findsOneWidget);

        await type(tester, 'paredes');

        expect(find.text('3 CLIENTAS'), findsOneWidget);
        expect(find.text('Ana Torres'), findsNothing);
        // El teléfono, en grupos de tres para leerlo de corrido.
        expect(find.text('+51 987 654 321 · 45678912'), findsOneWidget);
        // Solo Mariana: Camila tiene documento y fecha de nacimiento.
        expect(find.text('Faltan datos'), findsOneWidget);
        expect(toneOf(tester, 'Faltan datos'), StatusTone.attention);

        await tester.tap(find.text('Ver más'));
        await tester.pumpAndSettle();
        expect(find.text('Rocío Paredes Vega'), findsOneWidget);
        expect(find.text('Ver más'), findsNothing);
      },
    );

    testWidgets('si nadie coincide, lo dice', (tester) async {
      await pumpClients(tester);

      await type(tester, 'zzz');

      expect(
        find.text('Ninguna clienta con ese nombre, teléfono o documento.'),
        findsOneWidget,
      );
    });

    testWidgets('si no se pueden cargar lo dice y deja reintentar', (
      tester,
    ) async {
      await pumpClients(
        tester,
        setup: (gateway) => gateway.failure = const ClientsFailure(
          ClientsFailureReason.unexpected,
        ),
      );
      expect(
        find.text('No se han podido cargar las clientas.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Ana Torres'), findsOneWidget);
    });

    testWidgets(
      'la ficha enseña sus datos, sus alertas, sus faltas y lo que autoriza',
      (tester) async {
        await pumpClients(
          tester,
          setup: (gateway) => gateway.camilaAttendance = const ClientAttendance(
            total: 3,
            depositRequired: true,
          ),
        );

        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();

        expect(find.text('Clienta desde marzo de 2025'), findsOneWidget);
        expect(find.text('DNI 45678912'), findsOneWidget);
        // Su nacimiento, con los años que tiene.
        expect(find.textContaining('14 de mayo de 1994 · '), findsOneWidget);
        expect(find.textContaining(' años'), findsOneWidget);
        expect(find.text('Piel sensible'), findsOneWidget);
        expect(find.text('Suele llegar diez minutos antes.'), findsOneWidget);
        // Quien tiene permiso clínico lee lo que dicen las alertas.
        expect(find.text('Alergia al látex'), findsOneWidget);
        expect(gateway.clinicalReads, 1);
        expect(
          find.text('3 veces no se presentó o canceló tarde.'),
          findsOneWidget,
        );
        expect(
          find.text('Por sus faltas, su próxima cita pide adelanto.'),
          findsOneWidget,
        );
        expect(find.text('Sí · 12 mar 2025'), findsOneWidget);
        expect(find.text('No · 12 mar 2025'), findsOneWidget);
        expect(find.text('Sin responder'), findsOneWidget);
        // El sí, en orden; el no, una respuesta más; sin responder, algo que falta.
        expect(toneOf(tester, 'Sí · 12 mar 2025'), StatusTone.positive);
        expect(toneOf(tester, 'No · 12 mar 2025'), StatusTone.neutral);
        expect(toneOf(tester, 'Sin responder'), StatusTone.attention);

        await tester.tap(find.byTooltip('Volver a Clientas'));
        await tester.pumpAndSettle();
        expect(find.text('DNI 45678912'), findsNothing);
        expect(find.text('5 CLIENTAS'), findsOneWidget);
      },
    );

    testWidgets('desde su ficha se le reserva una cita', (tester) async {
      await pumpClients(tester);
      booked.clear();
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nueva cita'));
      await tester.pumpAndSettle();
      expect(booked, ['camila']);
    });

    testWidgets('sin permiso clínico se sabe que hay alertas, no qué dicen', (
      tester,
    ) async {
      await pumpClients(tester, clinicalPermission: false);

      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Tiene alertas en su ficha'), findsOneWidget);
      expect(find.text('Alergia al látex'), findsNothing);
      // Sin permiso no hay pestañas ni se pide su ficha clínica.
      expect(gateway.clinicalReads, 0);
      expect(find.text('Ficha clínica'), findsNothing);
      expect(find.text('Fotos'), findsNothing);
      expect(find.text('Documentos'), findsNothing);
    });

    testWidgets(
      'en un centro sin ficha clínica no hay alertas ni ficha, pero sí lo firmado',
      (tester) async {
        // Una peluquería: quien entra tiene el permiso, pero el centro no lleva ficha.
        await pumpClients(tester, clinicalRecord: false, clinicalPhotos: false);

        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();

        expect(find.text('ALERTAS DE SU FICHA'), findsNothing);
        expect(find.text('Sin alertas en su ficha'), findsNothing);
        expect(find.text('Ficha clínica'), findsNothing);
        expect(find.text('Fotos'), findsNothing);
        // Ni se le pregunta al servidor por lo que el centro no tiene.
        expect(gateway.clinicalReads, 0);
        // Lo que vale para cualquier negocio sigue ahí: arriba, de un vistazo, y su bloque.
        expect(find.text('FALTAS'), findsNWidgets(2));
        expect(find.text('LO QUE HA AUTORIZADO'), findsOneWidget);
        // De lo que autoriza, todo menos las fotos que este centro no hace.
        expect(find.text('Recibir novedades y ofertas'), findsOneWidget);
        expect(find.text('Fotos de sus sesiones'), findsNothing);

        // Los consentimientos no son de la ficha: lo firmado se ve igual.
        await tester.tap(find.text('Documentos'));
        await tester.pumpAndSettle();
        expect(find.text('DOCUMENTOS FIRMADOS'), findsOneWidget);
        expect(find.text('Depilación láser axilas'), findsOneWidget);
        expect(gateway.clinicalReads, 0);
      },
    );

    testWidgets(
      'un centro con ficha clínica pero sin fotos no enseña esa pestaña',
      (tester) async {
        await pumpClients(tester, clinicalPhotos: false);

        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();

        expect(find.text('ALERTAS DE SU FICHA'), findsOneWidget);
        expect(find.text('Ficha clínica'), findsOneWidget);
        expect(find.text('Fotos'), findsNothing);
      },
    );

    testWidgets(
      'una ficha sin datos completos lo avisa, y sin alertas lo dice',
      (tester) async {
        await pumpClients(tester);
        await type(tester, 'mariana');

        await tester.tap(find.text('Mariana Paredes Luna'));
        await tester.pumpAndSettle();

        expect(find.textContaining('le falta el documento'), findsOneWidget);
        expect(find.text('Sin alertas en su ficha'), findsOneWidget);
        expect(
          find.text('Ninguna: nunca ha faltado ni cancelado tarde.'),
          findsOneWidget,
        );
        expect(find.text('DOCUMENTO'), findsNothing);
      },
    );

    testWidgets(
      'con permiso clínico se lee su ficha clínica, pedida una sola vez',
      (tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ficha clínica'));
        await tester.pumpAndSettle();

        expect(find.text('Vigente hasta el 12 nov 2027'), findsOneWidget);
        expect(
          toneOf(tester, 'Vigente hasta el 12 nov 2027'),
          StatusTone.positive,
        );
        expect(find.text('Isotretinoína'), findsOneWidget);
        // Las notas, de la más reciente a la más antigua, cada una con su servicio si se
        // sabe; la que quedó a medias lo dice.
        expect(
          find.text('19 nov 2026 · Depilación láser axilas'),
          findsOneWidget,
        );
        expect(find.text('Fototipo: III · Zona: Axilas'), findsOneWidget);
        expect(find.text('Sin incidencias.'), findsOneWidget);
        expect(find.text('12 nov 2026'), findsOneWidget);
        expect(toneOf(tester, 'Sin terminar'), StatusTone.attention);
        // Lo firmado ya no está en la ficha: tiene su pestaña.
        expect(find.text('DOCUMENTOS FIRMADOS'), findsNothing);
        expect(
          find.text('10 nov 2026 · Tinte de pestañas · Sin reacción'),
          findsOneWidget,
        );

        // Cambiar de pestaña no vuelve a pedirla: cada consulta queda registrada.
        await tester.tap(find.text('Fotos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Resumen'));
        await tester.pumpAndSettle();
        expect(gateway.clinicalReads, 1);
        expect(find.text('Alergia al látex'), findsOneWidget);
      },
    );

    testWidgets('sus fotos salen por visita, antes y después, y se abren', (
      tester,
    ) async {
      await pumpClients(tester);
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fotos'));
      await tester.pumpAndSettle();

      // Dos visitas, la más reciente arriba; en la otra no hubo fotos de después.
      expect(find.textContaining('19 de noviembre de 2026'), findsOneWidget);
      expect(find.textContaining('12 de noviembre de 2026'), findsOneWidget);
      expect(
        tester.getTopLeft(find.textContaining('19 de noviembre de 2026')).dy,
        lessThan(
          tester.getTopLeft(find.textContaining('12 de noviembre de 2026')).dy,
        ),
      );
      expect(find.text('No se hicieron.'), findsOneWidget);
      expect(gateway.photosRead, hasLength(3));

      await tester.tap(find.bySemanticsLabel('Foto 1').first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Cerrar la foto'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar la foto'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Cerrar la foto'), findsNothing);
      expect(find.textContaining('19 de noviembre de 2026'), findsOneWidget);
    });

    testWidgets(
      'las alertas se anotan y se retiran; las del cuestionario, no',
      (tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ficha clínica'));
        await tester.pumpAndSettle();

        // Dos alertas, y solo la anotada a mano se puede retirar. Siguen también a la
        // vista en la columna de sus datos: aquí se cuentan las de la ficha clínica.
        Finder inClinical(Finder finder) => find.descendant(
          of: find.byType(ClientClinicalView),
          matching: finder,
        );
        expect(inClinical(find.text('Alergia al látex')), findsOneWidget);
        expect(inClinical(find.text('Toma isotretinoína')), findsOneWidget);
        expect(find.text('De su cuestionario de salud'), findsOneWidget);
        expect(find.text('Retirar'), findsOneWidget);

        // Retirar pide confirmación.
        await tester.tap(find.text('Retirar'));
        await tester.pumpAndSettle();
        expect(
          find.text('¿Retirarla? Deja de avisar, pero no se borra.'),
          findsOneWidget,
        );
        expect(gateway.camilaAlerts, hasLength(2));
        await tester.tap(find.text('Retirar'));
        await tester.pumpAndSettle();
        expect(find.text('Alergia al látex'), findsNothing);
        expect(gateway.camilaAlerts?.single.id, 'alerta-cuestionario');

        // Anotar una: sin escribir nada no se guarda.
        await tester.tap(find.text('Anotar una alerta'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Guardar'),
              )
              .onPressed,
          isNull,
        );
        await tester.tap(find.text('Contraindicación'));
        await tester.enterText(
          find.widgetWithText(TextField, 'Qué hay que tener en cuenta'),
          '  No usar láser en la zona tatuada ',
        );
        await tester.pump();
        await tester.tap(find.text('Guardar'));
        await tester.pumpAndSettle();

        final added = gateway.camilaAlerts!.last;
        expect(added.kind, AlertKind.contraindication);
        expect(added.description, 'No usar láser en la zona tatuada');
        expect(
          inClinical(find.text('No usar láser en la zona tatuada')),
          findsOneWidget,
        );
        expect(find.text('Anotar una alerta'), findsOneWidget);

        // En el resumen salen las que quedan.
        await tester.tap(find.text('Resumen'));
        await tester.pumpAndSettle();
        expect(find.text('Alergia al látex'), findsNothing);
        expect(find.text('No usar láser en la zona tatuada'), findsOneWidget);
      },
    );

    testWidgets('una prueba de alergia se anota con su fecha y su resultado', (
      tester,
    ) async {
      await pumpClients(tester);
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ficha clínica'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Anotar una prueba'));
      await tester.tap(find.text('Anotar una prueba'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Fecha'),
        '32/13/2026',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Producto o sustancia'),
        'Tinte de cejas',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Resultado'),
        'Leve enrojecimiento',
      );
      await tester.pump();
      await tester.ensureVisible(find.text('Guardar'));
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      // Una fecha que no existe no se guarda.
      expect(gateway.allergyTests, isEmpty);
      expect(find.text('Esa fecha no existe.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Fecha'),
        '17/11/2026',
      );
      await tester.ensureVisible(find.text('Guardar'));
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(gateway.allergyTests.single.testedOn, DateTime(2026, 11, 17));
      expect(gateway.allergyTests.single.substance, 'Tinte de cejas');
      expect(
        find.text('17 nov 2026 · Tinte de cejas · Leve enrojecimiento'),
        findsOneWidget,
      );
    });

    testWidgets('un documento firmado se abre: su PDF', (tester) async {
      await pumpClients(tester);
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Documentos'));
      await tester.pumpAndSettle();
      expect(find.text('Ver'), findsNWidgets(3));
      // Un consentimiento se reconoce por su servicio; el cuestionario, por sí.
      expect(find.text('Depilación láser axilas'), findsOneWidget);
      expect(
        find.text('Consentimiento · 19 nov 2026 · firma también Rosa Paredes'),
        findsOneWidget,
      );
      expect(find.text('Cuestionario de salud'), findsOneWidget);
      // El consentimiento que vale para más citas dice hasta cuándo; los demás, nada.
      expect(find.text('Vale hasta el 19 nov 2027'), findsOneWidget);
      expect(find.textContaining('Caducó'), findsNothing);
      // Hasta que se abre uno no se descarga ninguno: cada descarga queda registrada.
      expect(gateway.documentsRead, isEmpty);

      // El más reciente es el consentimiento.
      await tester.ensureVisible(find.text('Ver').first);
      await tester.tap(find.text('Ver').first);
      await tester.pumpAndSettle();
      expect(gateway.documentsRead, ['doc-consentimiento']);
      expect(find.text('PDF de mentira'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar el documento'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ver').last);
      await tester.pumpAndSettle();
      expect(gateway.documentsRead.last, 'doc-cuestionario');
      expect(find.text('PDF de mentira'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar el documento'));
      await tester.pumpAndSettle();

      // Uno cuyo servicio no llegó a iniciarse dice que está sin cerrar, y se lee igual.
      expect(find.text('Sin cerrar'), findsOneWidget);
      expect(toneOf(tester, 'Sin cerrar'), StatusTone.neutral);
      await tester.tap(find.text('Ver').at(1));
      await tester.pumpAndSettle();
      expect(gateway.documentsRead.last, 'doc-sin-cerrar');
      expect(find.text('PDF de mentira'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar el documento'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Cerrar el documento'), findsNothing);
      expect(find.text('DOCUMENTOS FIRMADOS'), findsOneWidget);
    });

    testWidgets('el saldo a favor lo ve quien lleva la caja', (tester) async {
      await pumpClients(tester);
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();
      // Arriba, de un vistazo, y en su bloque.
      expect(find.text('SALDO A FAVOR'), findsNWidgets(2));
      expect(find.textContaining('40.00'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Volver a Clientas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ana Torres'));
      await tester.pumpAndSettle();
      expect(find.text('No tiene saldo a favor.'), findsOneWidget);
    });

    testWidgets('una clínica ve la misma pantalla hablando de sus pacientes', (
      tester,
    ) async {
      await pumpClients(
        tester,
        noun: const ClientNoun(
          singular: 'paciente',
          plural: 'pacientes',
          feminine: false,
        ),
      );

      expect(find.text('Pacientes'), findsOneWidget);
      expect(find.text('Nuevo paciente'), findsOneWidget);
      expect(find.textContaining('PACIENTES'), findsOneWidget);
      expect(find.textContaining('lienta'), findsNothing);

      await type(tester, 'nadie-con-este-nombre');
      expect(
        find.text('Ningún paciente con ese nombre, teléfono o documento.'),
        findsOneWidget,
      );
    });

    testWidgets('el saldo dice de dónde vino y en qué se gastó', (
      tester,
    ) async {
      await pumpClients(tester);
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();

      // Del más reciente al más antiguo.
      expect(find.text('Usado en una venta'), findsOneWidget);
      expect(find.text('− S/ 10.00'), findsOneWidget);
      expect(find.text('De un adelanto'), findsOneWidget);
      expect(find.text('+ S/ 50.00'), findsOneWidget);
      // Devolverlo en dinero no es cosa de recepción.
      expect(find.text('Devolver en dinero'), findsNothing);
    });

    testWidgets('una administradora devuelve el saldo en dinero', (
      tester,
    ) async {
      await pumpClients(tester, admin: true);
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Devolver en dinero'));
      await tester.tap(find.text('Devolver en dinero'));
      await tester.pumpAndSettle();
      bool canRefund() =>
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Devolver'),
              )
              .onPressed !=
          null;
      // Llega escrito el saldo entero; falta decir con qué se devuelve.
      expect(find.widgetWithText(TextField, 'Importe'), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(canRefund(), isFalse);
      await tester.tap(find.text('Yape'));
      await tester.pump();
      // No se devuelve más de lo que tiene.
      await tester.enterText(find.widgetWithText(TextField, 'Importe'), '45');
      await tester.pump();
      expect(find.text('Más de lo que tiene'), findsOneWidget);
      expect(canRefund(), isFalse);

      await tester.enterText(
        find.widgetWithText(TextField, 'Importe'),
        '15,50',
      );
      await tester.pump();
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Devolver'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Devolver'));
      await tester.pumpAndSettle();

      expect(gateway.creditRefunds.single, (
        clientId: 'camila',
        amount: 15.5,
        methodId: 'yape',
      ));
      // El saldo baja y la devolución queda entre sus movimientos.
      // También en el vistazo de arriba.
      expect(find.text('S/ 24.50'), findsNWidgets(2));
      expect(find.text('Devuelto en dinero'), findsOneWidget);
      expect(find.text('− S/ 15.50'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Importe'), findsNothing);
    });

    testWidgets('si la devolución no sale, lo dice y se puede reintentar', (
      tester,
    ) async {
      await pumpClients(tester, admin: true);
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Devolver en dinero'));
      await tester.tap(find.text('Devolver en dinero'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Efectivo'));
      await tester.pump();
      gateway.failure = const ClientsFailure(ClientsFailureReason.cashClosed);

      await tester.tap(find.widgetWithText(FilledButton, 'Devolver'));
      await tester.pumpAndSettle();

      expect(
        find.text('La caja está cerrada. Hay que abrirla para seguir.'),
        findsOneWidget,
      );
      expect(gateway.creditRefunds, isEmpty);
      expect(find.widgetWithText(TextField, 'Importe'), findsOneWidget);
    });

    testWidgets('una profesional no ve el saldo', (tester) async {
      await pumpClients(tester, frontDesk: false);
      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();

      expect(find.text('SALDO A FAVOR'), findsNothing);
      expect(find.text('FALTAS'), findsNWidgets(2));
    });

    testWidgets('una clienta sin nada en su ficha clínica lo dice', (
      tester,
    ) async {
      await pumpClients(tester);
      await tester.tap(find.text('Ana Torres'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ficha clínica'));
      await tester.pumpAndSettle();
      expect(find.text('Sin rellenar'), findsOneWidget);
      expect(toneOf(tester, 'Sin rellenar'), StatusTone.neutral);
      expect(find.text('Ninguna todavía.'), findsOneWidget);
      expect(find.text('Ninguna anotada.'), findsOneWidget);

      await tester.tap(find.text('Fotos'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no tiene fotos de sus sesiones.'), findsOneWidget);
    });

    testWidgets('una ficha que ya no existe lo dice, sin reintentar', (
      tester,
    ) async {
      await pumpClients(tester);
      // Otra tablet la fusiona con otra ficha mientras se ve la lista.
      gateway.clients.removeWhere((client) => client.id == 'ana');

      await tester.tap(find.text('Ana Torres'));
      await tester.pumpAndSettle();

      expect(find.text('Esta ficha ya no está disponible.'), findsOneWidget);
      expect(find.text('Reintentar'), findsNothing);
    });

    group('las etiquetas del centro', () {
      Future<void> openTags(WidgetTester tester) async {
        await pumpClients(tester);
        await tester.tap(find.widgetWithText(OutlinedButton, 'Etiquetas'));
        await tester.pumpAndSettle();
      }

      /// El color de un selector: el primero es el de la etiqueta nueva.
      Finder swatch(int? color) => find.byKey(ValueKey<int?>(color));

      testWidgets('dice cuáles se ofrecen y cuáles ya no', (tester) async {
        await openTags(tester);
        expect(find.byType(ClientTagsView), findsOneWidget);
        expect(find.text('2 en uso'), findsOneWidget);
        expect(find.text('VIP'), findsOneWidget);
        expect(find.text('Prefiere tardes'), findsOneWidget);
        expect(find.text('YA NO SE OFRECEN'), findsOneWidget);
        expect(find.text('Piel sensible'), findsOneWidget);
        expect(
          find.text('No se pone a nadie más. Quien la tiene la conserva.'),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip('Cerrar las etiquetas'));
        await tester.pumpAndSettle();
        expect(find.byType(ClientTagsView), findsNothing);
      });

      testWidgets('se añade una con su color', (tester) async {
        await openTags(tester);
        bool canAdd() =>
            tester
                .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Añadir etiqueta'),
                )
                .onPressed !=
            null;
        expect(canAdd(), isFalse);
        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre de la etiqueta nueva'),
          'Embarazada',
        );
        await tester.pump();
        await tester.tap(swatch(tagPalette[3]));
        await tester.pump();
        await tester.tap(find.text('Añadir etiqueta'));
        await tester.pumpAndSettle();

        expect(gateway.centerTags.last.name, 'Embarazada');
        expect(gateway.centerTags.last.color, tagPalette[3]);
        expect(find.text('3 en uso'), findsOneWidget);
        expect(find.text('Embarazada'), findsOneWidget);
        // Queda listo para la siguiente.
        expect(canAdd(), isFalse);
      });

      testWidgets('un nombre repetido se dice y no se añade', (tester) async {
        await openTags(tester);
        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre de la etiqueta nueva'),
          'vip',
        );
        await tester.pump();
        await tester.tap(find.text('Añadir etiqueta'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Ya hay una etiqueta'), findsOneWidget);
        expect(gateway.centerTags, hasLength(3));
      });

      testWidgets('se le cambia el nombre y el color', (tester) async {
        await openTags(tester);
        await tester.tap(find.widgetWithText(TextButton, 'Editar').first);
        await tester.pumpAndSettle();
        // Llega con lo que tiene: su nombre y su color, marcado.
        expect(find.widgetWithText(TextField, 'VIP'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre'),
          'Clienta VIP',
        );
        await tester.pump();
        await tester.tap(swatch(null).last);
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();

        final saved = gateway.tagUpdates.single;
        expect(
          (saved.id, saved.name, saved.color, saved.active),
          ('vip', 'Clienta VIP', null, true),
        );
        expect(find.text('Clienta VIP'), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'Guardar'), findsNothing);
      });

      testWidgets('se deja de ofrecer y se vuelve a ofrecer', (tester) async {
        await openTags(tester);
        await tester.tap(find.widgetWithText(TextButton, 'Editar').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dejar de ofrecer'));
        await tester.pumpAndSettle();
        final retired = gateway.tagUpdates.single;
        expect(
          (retired.id, retired.name, retired.active),
          ('tardes', 'Prefiere tardes', false),
        );
        expect(find.text('1 en uso'), findsOneWidget);
        expect(find.text('Volver a ofrecer'), findsNWidgets(2));

        await tester.tap(find.text('Volver a ofrecer').first);
        await tester.pumpAndSettle();
        final restored = gateway.tagUpdates.last;
        expect((restored.id, restored.active), ('sensible', true));
        expect(find.text('2 en uso'), findsOneWidget);
      });

      testWidgets('si no se pueden cargar, se dice y se reintenta', (
        tester,
      ) async {
        await pumpClients(tester);
        gateway.failure = const ClientsFailure(
          ClientsFailureReason.unreachable,
        );
        await tester.tap(find.widgetWithText(OutlinedButton, 'Etiquetas'));
        // Sin dejar pasar el tiempo: la app vuelve a intentarlo sola al poco.
        await tester.pump();
        await tester.pump();
        expect(
          find.text('No se han podido cargar las etiquetas.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Reintentar'));
        await tester.pumpAndSettle();
        expect(find.text('2 en uso'), findsOneWidget);
      });

      testWidgets('una profesional no las ordena', (tester) async {
        await pumpClients(tester, frontDesk: false);
        expect(find.widgetWithText(OutlinedButton, 'Etiquetas'), findsNothing);
      });

      testWidgets('en la ficha cada etiqueta lleva su color', (tester) async {
        await pumpClients(
          tester,
          setup: (gateway) => gateway.tagsOf['camila'] = {'vip', 'tardes'},
        );
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        // «VIP» tiene color; «Prefiere tardes» no, y va sin punto.
        final dots = tester.widgetList<TagDot>(
          find.descendant(
            of: find.byType(ClientRecordView),
            matching: find.byType(TagDot),
          ),
        );
        expect(dots.map((dot) => dot.color), [0xFFC9A227]);
      });
    });

    group('sus citas', () {
      Future<void> openCamilaRecord(WidgetTester tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
      }

      Color? colorOf(WidgetTester tester, String text) =>
          tester.widget<Text>(find.text(text)).style?.color;

      /// El tono de la etiqueta de una cita: «No se presentó» también está en las faltas.
      StatusTone visitTone(WidgetTester tester, String label) =>
          toneOf(tester, label, within: ClientVisitsBlock);

      testWidgets('las veces que ha venido y lo que tiene por delante', (
        tester,
      ) async {
        await openCamilaRecord(tester);

        // De un vistazo: las veces que ha venido, la última y la próxima.
        Finder figure(String label) => find.descendant(
          // En la ficha: la lista de detrás también dice «PRÓXIMA CITA».
          of: find
              .ancestor(
                of: find.descendant(
                  of: find.byType(ClientRecordView),
                  matching: find.text(label),
                ),
                matching: find.byType(Column),
              )
              .first,
          matching: find.byType(Text),
        );
        expect(tester.widgetList<Text>(figure('VISITAS')).map((t) => t.data), [
          'VISITAS',
          '4',
        ]);
        expect(
          tester.widgetList<Text>(figure('ÚLTIMA VISITA')).map((t) => t.data),
          ['ÚLTIMA VISITA', '3 nov 2025'],
        );
        // Lo de este año, con su día de la semana y su hora; sin el año. Arriba, de un
        // vistazo, y en sus citas.
        expect(
          tester.widgetList<Text>(figure('PRÓXIMA CITA')).map((t) => t.data),
          ['PRÓXIMA CITA', '26 nov · 10:00'],
        );
        expect(
          find.descendant(
            of: find.byType(ClientVisitsBlock),
            matching: find.text('jue, 26 nov · 10:00'),
          ),
          findsOneWidget,
        );
        expect(
          find.text('Limpieza facial profunda · Carla Rojas'),
          findsNWidgets(2),
        );
        expect(find.text('S/ 120.00'), findsOneWidget);
        // A la que le falta el adelanto, se dice.
        expect(visitTone(tester, 'Falta el adelanto'), StatusTone.attention);
      });

      testWidgets('en las anteriores se dice lo que no ocurrió', (
        tester,
      ) async {
        await openCamilaRecord(tester);

        // En sus citas, y arriba como su última visita.
        expect(find.text('3 nov 2025'), findsNWidgets(2));
        // La que se hizo, finalizada y con su importe.
        expect(visitTone(tester, 'Finalizada'), StatusTone.positive);
        expect(find.text('S/ 165.00'), findsOneWidget);
        expect(visitTone(tester, 'No se presentó'), StatusTone.critical);
        // No la canceló ella: se dice, para que no parezca que falla a sus citas.
        expect(
          visitTone(tester, 'Cancelada por el centro'),
          StatusTone.inactive,
        );
        // Un servicio que al final no se hizo.
        expect(
          colorOf(tester, 'Manicura (no realizado) · Marta Díaz'),
          AppColors.inkMuted,
        );
      });

      testWidgets('de entrada tres anteriores, y «Ver más» trae el resto', (
        tester,
      ) async {
        await openCamilaRecord(tester);
        expect(gateway.visitLimits, [3]);
        expect(find.text('Sin cerrar'), findsNothing);
        expect(find.text('Pedicura · Marta Díaz'), findsNothing);

        // El de las citas, no el de las faltas.
        final more = find.descendant(
          of: find.byType(ClientVisitsBlock),
          matching: find.text('Ver más'),
        );
        await tester.ensureVisible(more);
        await tester.tap(more);
        await tester.pumpAndSettle();

        expect(gateway.visitLimits, [3, 18]);
        expect(visitTone(tester, 'Sin cerrar'), StatusTone.attention);
        // Vino, pero no se le hizo nada: ya no cuenta, sin importe.
        expect(visitTone(tester, 'No realizada'), StatusTone.inactive);
        expect(find.text('Pedicura · Marta Díaz'), findsNWidgets(3));
        expect(more, findsNothing);
      });

      testWidgets('una ficha sin citas lo dice', (tester) async {
        await pumpClients(tester);
        await type(tester, 'mariana');
        await tester.tap(find.text('Mariana Paredes Luna'));
        await tester.pumpAndSettle();

        expect(find.text('Nunca'), findsOneWidget);
        expect(find.text('Sin cita'), findsOneWidget);
        expect(find.text('Sin citas por delante'), findsOneWidget);
        expect(find.text('ANTERIORES'), findsNothing);
      });
    });

    group('el detalle de una cita', () {
      /// Lo que se ve en el detalle de la cita, no en la ficha que queda detrás.
      Finder inVisit(Finder finder) =>
          find.descendant(of: find.byType(ClientVisitView), matching: finder);

      Future<void> openCamila(
        WidgetTester tester, {
        bool frontDesk = true,
        bool clinicalPermission = true,
        String? tab,
      }) async {
        await pumpClients(
          tester,
          frontDesk: frontDesk,
          clinicalPermission: clinicalPermission,
        );
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        if (tab != null) {
          await tester.tap(find.text(tab));
          await tester.pumpAndSettle();
        }
      }

      Future<void> reach(WidgetTester tester, Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      testWidgets('una cita del historial se abre, con sus servicios', (
        tester,
      ) async {
        await openCamila(tester);

        await reach(tester, find.byKey(const ValueKey('cita-ultima')));

        expect(gateway.visitsOpened, ['cita-ultima']);
        expect(find.byType(ClientVisitView), findsOneWidget);
        expect(
          inVisit(find.text('Lunes, 3 de noviembre de 2025')),
          findsOneWidget,
        );
        expect(
          toneOf(tester, 'Finalizada', within: ClientVisitView),
          StatusTone.positive,
        );
        expect(inVisit(find.text('Limpieza facial profunda')), findsOneWidget);
        expect(inVisit(find.text('con Carla Rojas')), findsOneWidget);
        // El que no se hizo, se dice.
        expect(inVisit(find.text('Manicura')), findsOneWidget);
        expect(
          toneOf(tester, 'No realizado', within: ClientVisitView),
          StatusTone.inactive,
        );
        // Y por qué, como se escribió entonces.
        expect(inVisit(find.text('«Tenía prisa»')), findsOneWidget);
        // De esta no se guardó nada clínico, ni se cobró: se dice, para que no parezca
        // que falta.
        expect(
          inVisit(find.text('De este servicio no hay nada apuntado.')),
          findsOneWidget,
        );
        expect(
          inVisit(find.text('En esta cita no se le pidió.')),
          findsOneWidget,
        );
        expect(
          inVisit(find.text('No se ha cobrado nada de esta cita.')),
          findsOneWidget,
        );
        // Lo clínico sale de la ficha ya pedida: abrir una cita no la pide otra vez.
        expect(gateway.clinicalReads, 1);

        await tester.tap(find.byTooltip('Volver a la ficha'));
        await tester.pumpAndSettle();
        expect(find.byType(ClientVisitView), findsNothing);
        expect(find.text('ANTERIORES'), findsOneWidget);
      });

      testWidgets(
        'de una cita que canceló el centro se lee el motivo y quién lo apuntó',
        (tester) async {
          await openCamila(tester);

          await reach(tester, find.byKey(const ValueKey('cita-cancelada')));

          expect(
            toneOf(tester, 'Cancelada por el centro', within: ClientVisitView),
            StatusTone.inactive,
          );
          expect(
            inVisit(
              find.text(
                '«Marta está enferma» · lo apuntó Lucía Vega, 5 oct, 9:12',
              ),
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets('de una falta se lee quién la apuntó y cuándo', (
        tester,
      ) async {
        await openCamila(tester);

        await reach(tester, find.byKey(const ValueKey('cita-falta')));

        expect(
          inVisit(find.text('lo apuntó Lucía Vega, 20 oct, 12:40')),
          findsOneWidget,
        );
      });

      testWidgets(
        'si vino y no se le hizo nada, el porqué se lee una vez, arriba',
        (tester) async {
          await openCamila(tester);
          final more = find.descendant(
            of: find.byType(ClientVisitsBlock),
            matching: find.text('Ver más'),
          );
          await reach(tester, more);

          await reach(tester, find.byKey(const ValueKey('cita-sin-hacer')));

          expect(
            toneOf(tester, 'No realizada', within: ClientVisitView),
            StatusTone.inactive,
          );
          expect(
            inVisit(
              find.textContaining('«Contraindicación» · lo apuntó Carla Rojas'),
            ),
            findsOneWidget,
          );
          // En su único servicio no se repite.
          expect(inVisit(find.text('«Contraindicación»')), findsNothing);
        },
      );

      testWidgets(
        'la cita en la que no firmó dice que su consentimiento seguía vigente, y lo abre',
        (tester) async {
          await pumpClients(
            tester,
            setup: (gateway) => gateway.lastVisitCover = (
              documentId: 'doc-consentimiento',
              signedOn: DateTime(2025, 10, 3),
            ),
          );
          await tester.tap(find.text('Camila Paredes Ríos'));
          await tester.pumpAndSettle();
          await reach(tester, find.byKey(const ValueKey('cita-ultima')));

          expect(inVisit(find.text('CONSENTIMIENTO')), findsOneWidget);
          expect(
            inVisit(
              find.text(
                'No firmó en esta cita: seguía vigente el del 3 oct 2025.',
              ),
            ),
            findsOneWidget,
          );
          // Se abre el documento de entonces, no uno de esta cita.
          await reach(tester, inVisit(find.text('Ver')));
          expect(gateway.documentsRead, ['doc-consentimiento']);
        },
      );

      testWidgets(
        'desde sus fotos se va a la cita, con todo lo de ese día junto',
        (tester) async {
          await openCamila(tester, tab: 'Fotos');

          // La más reciente, la del 19.
          await reach(tester, find.text('Ir a la cita').first);
          expect(gateway.visitsOpened, ['cita-19']);

          // Del láser: lo que firmó, lo que respondió, la nota y las fotos.
          expect(inVisit(find.text('Depilación láser axilas')), findsOneWidget);
          expect(inVisit(find.text('con Lucía Fernández')), findsOneWidget);
          expect(inVisit(find.text('CONSENTIMIENTO')), findsOneWidget);
          expect(
            inVisit(
              find.text('Firmado el 19 nov 2026 · firma también Rosa Paredes'),
            ),
            findsOneWidget,
          );
          expect(
            inVisit(find.text('PREGUNTAS DEL TRATAMIENTO')),
            findsOneWidget,
          );
          expect(
            inVisit(find.text('¿Ha tomado el sol esta semana?')),
            findsOneWidget,
          );
          expect(inVisit(find.text('NOTA DE SESIÓN')), findsOneWidget);
          expect(
            inVisit(find.text('Fototipo: III · Zona: Axilas')),
            findsOneWidget,
          );
          expect(inVisit(find.text('FOTOS DE ANTES')), findsOneWidget);
          expect(inVisit(find.text('FOTOS DE DESPUÉS')), findsOneWidget);
          expect(inVisit(find.bySemanticsLabel('Foto 1')), findsNWidgets(2));
          // Del otro servicio de esa cita no se guardó nada.
          expect(inVisit(find.text('Diseño de cejas')), findsOneWidget);
          expect(
            inVisit(find.text('De este servicio no hay nada apuntado.')),
            findsOneWidget,
          );
          // Su cuestionario seguía vigente: confirmó que nada había cambiado.
          expect(
            inVisit(
              find.text(
                'Confirmó que nada había cambiado desde su último cuestionario.',
              ),
            ),
            findsOneWidget,
          );
          // El cobro: la venta y el adelanto, cada uno con la boleta que se pidió.
          expect(gateway.salesAsked, ['cita-19']);
          expect(inVisit(find.text('Ticket 0058')), findsOneWidget);
          expect(
            inVisit(find.text('Yape + Efectivo · cobró Rita Paz')),
            findsOneWidget,
          );
          expect(inVisit(find.text('Ticket 0051 · Adelanto')), findsOneWidget);
          expect(inVisit(find.text('Boleta de venta')), findsNWidgets(2));
          expect(gateway.clinicalReads, 1);

          // El consentimiento se lee desde ahí, y al cerrarlo se sigue en la cita.
          await reach(tester, inVisit(find.text('Ver')));
          expect(gateway.documentsRead, ['doc-consentimiento']);
          expect(find.text('PDF de mentira'), findsOneWidget);
          await tester.tap(find.byTooltip('Cerrar el documento'));
          await tester.pumpAndSettle();
          expect(find.byType(ClientVisitView), findsOneWidget);

          // Y sus fotos se abren igual.
          await reach(tester, inVisit(find.bySemanticsLabel('Foto 1')).first);
          expect(find.byTooltip('Cerrar la foto'), findsOneWidget);
        },
      );

      testWidgets(
        'desde lo que firmó se va a la cita en la que rellenó el cuestionario',
        (tester) async {
          await openCamila(tester, tab: 'Documentos');

          // El cuestionario es el último; cada documento lleva a su cita.
          expect(find.text('Ir a la cita'), findsNWidgets(3));
          await reach(tester, find.text('Ir a la cita').last);
          expect(gateway.visitsOpened, ['cita-12']);

          expect(
            inVisit(find.text('Lo rellenó entero en esta cita.')),
            findsOneWidget,
          );
          expect(inVisit(find.text('Isotretinoína')), findsOneWidget);
          // La nota quedó a medias, y su venta se anuló.
          expect(
            toneOf(tester, 'Sin terminar', within: ClientVisitView),
            StatusTone.attention,
          );
          expect(
            toneOf(tester, 'Anulada', within: ClientVisitView),
            StatusTone.critical,
          );

          // Su PDF se abre desde ahí.
          await reach(tester, inVisit(find.text('Ver')));
          expect(gateway.documentsRead, ['doc-cuestionario']);
        },
      );

      testWidgets(
        'una profesional ve lo clínico de la cita, pero no su cobro',
        (tester) async {
          await openCamila(tester, frontDesk: false, tab: 'Fotos');
          await reach(tester, find.text('Ir a la cita').first);

          expect(inVisit(find.text('NOTA DE SESIÓN')), findsOneWidget);
          expect(inVisit(find.text('COBRO')), findsNothing);
          expect(gateway.salesAsked, isEmpty);
        },
      );

      testWidgets(
        'sin permiso clínico se ve la cita y su cobro, y nada de lo clínico',
        (tester) async {
          await openCamila(tester, clinicalPermission: false);
          await reach(tester, find.byKey(const ValueKey('cita-ultima')));

          expect(
            inVisit(find.text('Limpieza facial profunda')),
            findsOneWidget,
          );
          expect(inVisit(find.text('COBRO')), findsOneWidget);
          expect(inVisit(find.text('CUESTIONARIO DE SALUD')), findsNothing);
          // No puede ver nada de eso: no se le dice que no hay nada.
          expect(
            inVisit(find.text('De este servicio no hay nada apuntado.')),
            findsNothing,
          );
          expect(gateway.clinicalReads, 0);
        },
      );

      testWidgets('si la cita no se puede cargar, se dice y se reintenta', (
        tester,
      ) async {
        await openCamila(tester);
        gateway.failure = const ClientsFailure(ClientsFailureReason.unexpected);
        await reach(tester, find.byKey(const ValueKey('cita-ultima')));

        expect(find.text('No se ha podido cargar la cita.'), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(ClientVisitView),
            matching: find.text('Reintentar'),
          ),
        );
        await tester.pumpAndSettle();
        expect(inVisit(find.text('Limpieza facial profunda')), findsOneWidget);
      });
    });

    group('las faltas y las autorizaciones', () {
      Finder recordScroll() => find
          .descendant(
            of: find.byType(ClientRecordView),
            matching: find.byType(Scrollable),
          )
          .last;

      /// Las etiquetas de las faltas: «No se presentó» también está en sus citas.
      Finder faultTag(String label) =>
          statusTag(label, within: ClientAttendanceBlock);
      StatusTone faultTone(WidgetTester tester, String label) =>
          toneOf(tester, label, within: ClientAttendanceBlock);

      Future<void> openCamila(
        WidgetTester tester, {
        bool admin = false,
        bool frontDesk = true,
        void Function(FakeClientsGateway gateway)? setup,
      }) async {
        await pumpClients(
          tester,
          admin: admin,
          frontDesk: frontDesk,
          setup: setup,
        );
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
      }

      /// El «Cambiar» de esa autorización: cada una que se cambia de palabra tiene el suyo.
      Finder changeOf(String authorization) => find.descendant(
        of: find
            .ancestor(of: find.text(authorization), matching: find.byType(Row))
            .first,
        matching: find.text('Cambiar'),
      );

      Future<void> reach(WidgetTester tester, Finder target) async {
        await tester.scrollUntilVisible(
          target,
          120,
          scrollable: recordScroll(),
        );
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      testWidgets('una administradora justifica una falta, con su motivo', (
        tester,
      ) async {
        await openCamila(tester, admin: true);
        expect(find.text('6 oct 2026'), findsOneWidget);
        expect(faultTone(tester, 'No se presentó'), StatusTone.critical);
        await reach(tester, find.text('Justificar'));
        // Sin motivo no se justifica.
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Justificar la falta'),
              )
              .onPressed,
          isNull,
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Motivo'),
          'Estaba hospitalizada',
        );
        await tester.pumpAndSettle();
        await reach(tester, find.text('Justificar la falta'));
        expect(gateway.justified.single, (
          incidentId: 'falta-1',
          reason: 'Estaba hospitalizada',
        ));
        // Para tocar el botón la lista ha subido: se vuelve arriba a ver cómo ha quedado.
        await tester.drag(recordScroll(), const Offset(0, 2000));
        await tester.pumpAndSettle();
        // Ya no cuenta: su tipo queda junto al día, y el motivo debajo.
        expect(faultTone(tester, 'Justificada'), StatusTone.inactive);
        expect(find.text('No se presentó · 6 oct 2026'), findsOneWidget);
        expect(find.text('Estaba hospitalizada'), findsOneWidget);
        expect(find.text('Justificar'), findsNothing);
      });

      testWidgets('recepción ve las faltas, pero no las justifica', (
        tester,
      ) async {
        await openCamila(tester);
        expect(find.text('6 oct 2026'), findsOneWidget);
        expect(faultTone(tester, 'No se presentó'), StatusTone.critical);
        expect(find.text('Justificar'), findsNothing);
      });

      testWidgets('si son muchas, se enseñan las últimas', (tester) async {
        await openCamila(
          tester,
          setup: (gateway) => gateway.camilaAttendance = ClientAttendance(
            total: 5,
            depositRequired: true,
            incidents: [
              for (var index = 0; index < 5; index++)
                AttendanceIncident(
                  id: 'falta-$index',
                  noShow: index.isEven,
                  day: DateTime(2026, 10 - index, 6),
                  justification: index == 1 ? '' : null,
                ),
            ],
          ),
        );
        expect(faultTag('No se presentó'), findsNWidgets(2));
        // La justificada ya no cuenta: su tipo, junto al día.
        expect(find.text('Canceló tarde · 6 sept 2026'), findsOneWidget);
        expect(faultTone(tester, 'Justificada'), StatusTone.inactive);
        await reach(tester, find.text('Ver 2 más antiguas'));
        expect(faultTag('No se presentó'), findsNWidgets(3));
        expect(faultTone(tester, 'Canceló tarde'), StatusTone.attention);
      });

      testWidgets('recepción apunta que ya no quiere novedades', (
        tester,
      ) async {
        await openCamila(tester);
        await tester.scrollUntilVisible(
          changeOf('Recibir novedades y ofertas'),
          120,
          scrollable: recordScroll(),
        );
        // Se cambian de palabra las fotos y las novedades; la privacidad, no.
        expect(find.text('Cambiar'), findsNWidgets(2));
        expect(changeOf('Política de privacidad'), findsNothing);
        await reach(tester, changeOf('Recibir novedades y ofertas'));
        await reach(tester, find.text('Apuntar que no'));
        expect(gateway.answers.single, (
          kind: AuthorizationKind.marketing,
          accepted: false,
        ));
        expect(find.text('Apuntar que no'), findsNothing);

        // Y si cambia de idea, lo contrario: lo que ya dice no se vuelve a apuntar.
        await reach(tester, changeOf('Recibir novedades y ofertas'));
        expect(
          tester
              .widget<OutlinedButton>(
                find.widgetWithText(OutlinedButton, 'Apuntar que no'),
              )
              .onPressed,
          isNull,
        );
        await reach(tester, find.text('Apuntar que sí'));
        expect(gateway.answers.last.accepted, isTrue);
      });

      testWidgets('si es menor, se apunta también quién lo responde con ella', (
        tester,
      ) async {
        await openCamila(tester, setup: (gateway) => gateway.minor = true);
        await reach(tester, changeOf('Recibir novedades y ofertas'));
        expect(
          find.text('Es menor de edad: apunta quién lo responde con ella.'),
          findsOneWidget,
        );
        bool canAnswer() =>
            tester
                .widget<OutlinedButton>(
                  find.widgetWithText(OutlinedButton, 'Apuntar que sí'),
                )
                .onPressed !=
            null;
        // Sin saber quién responde con ella no se apunta nada.
        expect(canAnswer(), isFalse);
        await tester.enterText(
          find.widgetWithText(TextField, 'Su madre, padre o tutor'),
          ' Rosa Paredes ',
        );
        await tester.pump();
        expect(canAnswer(), isFalse);
        await tester.enterText(
          find.widgetWithText(TextField, 'Su documento'),
          'DNI 40112233',
        );
        await tester.pump();

        await reach(tester, find.text('Apuntar que sí'));

        expect(gateway.answers.single, (
          kind: AuthorizationKind.marketing,
          accepted: true,
        ));
        expect(gateway.guardians.single, (
          name: 'Rosa Paredes',
          document: 'DNI 40112233',
        ));
      });

      testWidgets('a una mayor de edad no se le pide a nadie más', (
        tester,
      ) async {
        await openCamila(tester);
        await reach(tester, changeOf('Recibir novedades y ofertas'));
        expect(find.text('Su madre, padre o tutor'), findsNothing);
        await reach(tester, find.text('Apuntar que sí'));
        expect(gateway.guardians.single, isNull);
      });

      testWidgets(
        'lo de las fotos de sus sesiones solo sale si el centro hace fotos',
        (tester) async {
          await openCamila(tester);
          await tester.scrollUntilVisible(
            find.text('Recibir novedades y ofertas'),
            120,
            scrollable: recordScroll(),
          );
          expect(find.text('Fotos de sus sesiones'), findsOneWidget);
        },
      );

      testWidgets(
        'quien dijo que no a las fotos puede cambiar de idea en recepción',
        (tester) async {
          await openCamila(tester);
          // Lo dijo en la tablet, y la tablet no se lo vuelve a preguntar: se apunta aquí.
          expect(
            find.textContaining('Se le pregunta en la tablet cuando llega'),
            findsNothing,
          );
          await reach(tester, changeOf('Fotos de sus sesiones'));
          expect(
            tester
                .widget<OutlinedButton>(
                  find.widgetWithText(OutlinedButton, 'Apuntar que no'),
                )
                .onPressed,
            isNull,
          );
          await reach(tester, find.text('Apuntar que sí'));
          expect(gateway.answers.single, (
            kind: AuthorizationKind.photos,
            accepted: true,
          ));

          // Y retirarlas, igual de fácil.
          await reach(tester, changeOf('Fotos de sus sesiones'));
          await reach(tester, find.text('Apuntar que no'));
          expect(gateway.answers.last, (
            kind: AuthorizationKind.photos,
            accepted: false,
          ));
        },
      );

      testWidgets(
        'las fotos que nunca ha respondido se le preguntan a ella en la tablet',
        (tester) async {
          await openCamila(
            tester,
            setup: (gateway) => gateway.camilaPhotos = null,
          );
          await tester.scrollUntilVisible(
            find.text('Fotos de sus sesiones'),
            120,
            scrollable: recordScroll(),
          );
          // Apuntarlo aquí antes le quitaría leerlo: la tablet no se lo volvería a preguntar.
          expect(changeOf('Fotos de sus sesiones'), findsNothing);
          expect(
            find.textContaining('Se le pregunta en la tablet cuando llega'),
            findsOneWidget,
          );
          // Lo demás sigue apuntándose de palabra.
          expect(changeOf('Recibir novedades y ofertas'), findsOneWidget);
        },
      );

      testWidgets(
        'la privacidad no se apunta de palabra: se dice dónde la acepta',
        (tester) async {
          await openCamila(
            tester,
            setup: (gateway) => gateway.privacyAccepted = null,
          );
          await tester.scrollUntilVisible(
            find.text('Política de privacidad'),
            120,
            scrollable: recordScroll(),
          );
          expect(changeOf('Política de privacidad'), findsNothing);
          expect(
            find.text(
              'Se le pide en la tablet cuando llega a una cita: la lee y la acepta ella.',
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets('con la privacidad aceptada no hay nada que explicar', (
        tester,
      ) async {
        await openCamila(tester);
        await tester.scrollUntilVisible(
          find.text('Política de privacidad'),
          120,
          scrollable: recordScroll(),
        );
        expect(find.textContaining('Se le pide en la tablet'), findsNothing);
      });

      testWidgets('una profesional no cambia autorizaciones', (tester) async {
        await openCamila(tester, frontDesk: false);
        await tester.scrollUntilVisible(
          find.text('Recibir novedades y ofertas'),
          120,
          scrollable: recordScroll(),
        );
        expect(find.text('Cambiar'), findsNothing);
      });
    });

    testWidgets('en la lista, cada clienta lleva sus etiquetas a la vista', (
      tester,
    ) async {
      await pumpClients(
        tester,
        setup: (gateway) => gateway.clients.add(
          const ClientListItem(
            id: 'elena',
            fullName: 'Elena Vargas Soto',
            phone: '+51933333333',
            fullRegistration: true,
            tags: [
              (name: 'Clienta de la casa', color: 0xFFC9A227),
              (name: 'Sensible al dolor', color: null),
            ],
          ),
        ),
      );
      await type(tester, 'elena');

      final row = find.ancestor(
        of: find.text('Elena Vargas Soto'),
        matching: find.byType(InkWell),
      );
      expect(
        find.descendant(of: row, matching: find.text('Clienta de la casa')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Sensible al dolor')),
        findsOneWidget,
      );
      // La que tiene color lleva su punto; la otra, no.
      expect(
        tester
            .widgetList<TagDot>(
              find.descendant(of: row, matching: find.byType(TagDot)),
            )
            .map((dot) => dot.color),
        [0xFFC9A227],
      );
    });

    group('mantenimiento y derechos', () {
      const twin = ClientListItem(
        id: 'camila2',
        fullName: 'Camila Paredes',
        phone: '+51987654321',
        fullRegistration: false,
      );

      Finder recordScroll() => find
          .descendant(
            of: find.byType(ClientRecordView),
            matching: find.byType(Scrollable),
          )
          // El primero es el de sus datos, a la izquierda; el resumen va después.
          .last;

      /// Abre la ficha de Camila como administradora y baja hasta el mantenimiento.
      Future<void> openMaintenance(
        WidgetTester tester, {
        void Function(FakeClientsGateway gateway)? setup,
      }) async {
        useTabletScreen(tester);
        gateway = FakeClientsGateway();
        setup?.call(gateway);
        seenExports = 0;
        await tester.pumpWidget(
          ProviderScope(
            retry: noRetry,
            overrides: [clientsGatewayProvider.overrideWithValue(gateway)],
            child: inApp(
              ClientsScreen(
                viewer: const ClientsViewer(
                  frontDesk: true,
                  admin: true,
                  clinicalPermission: true,
                  clinicalRecord: true,
                  clinicalPhotos: true,
                  currency: 'PEN',
                ),
                onSeeExports: () => seenExports++,
                onBook: null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        // Se usa poco: está aparte, detrás de su botón en la columna de sus datos.
        await tester.ensureVisible(find.text('Mantenimiento y derechos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mantenimiento y derechos'));
        await tester.pumpAndSettle();
      }

      Future<void> press(WidgetTester tester, Finder button) async {
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      testWidgets(
        'se pide el archivo con sus datos y se va a donde se guarda',
        (tester) async {
          await openMaintenance(tester);
          expect(find.text('MANTENIMIENTO Y DERECHOS'), findsOneWidget);
          // Quien no puede reservar no tiene «Nueva cita».
          expect(find.text('Nueva cita'), findsNothing);

          await press(tester, find.text('Preparar el archivo'));
          expect(gateway.exportsRequested, ['camila']);
          expect(
            find.textContaining('El archivo se está preparando'),
            findsOneWidget,
          );
          // Ya está pedido: no se pide dos veces.
          expect(find.text('Preparar el archivo'), findsNothing);

          await press(tester, find.text('Ir a Copia de los datos'));
          expect(seenExports, 1);
        },
      );

      testWidgets(
        'si el archivo no se puede pedir, se dice y se puede reintentar',
        (tester) async {
          await openMaintenance(tester);
          gateway.failure = const ClientsFailure(
            ClientsFailureReason.unexpected,
          );
          await press(tester, find.text('Preparar el archivo'));
          expect(
            find.text('No se ha podido preparar el archivo.'),
            findsOneWidget,
          );
          expect(find.text('Preparar el archivo'), findsOneWidget);
        },
      );

      testWidgets('suprimir sus datos se confirma y cierra la ficha', (
        tester,
      ) async {
        await openMaintenance(tester);
        await press(
          tester,
          find.widgetWithText(OutlinedButton, 'Suprimir sus datos'),
        );
        expect(
          find.text('¿Suprimir los datos de Camila Paredes Ríos?'),
          findsOneWidget,
        );
        expect(find.textContaining('No se puede deshacer.'), findsOneWidget);
        // La ficha baja sola hasta los botones: no quedan fuera de la pantalla.
        expect(
          find.text('Sí, suprimir sus datos').hitTestable(),
          findsOneWidget,
        );
        // Se puede volver atrás sin suprimir nada.
        await press(tester, find.widgetWithText(TextButton, 'Cancelar'));
        expect(gateway.suppressed, isEmpty);

        await press(
          tester,
          find.widgetWithText(OutlinedButton, 'Suprimir sus datos'),
        );
        await press(tester, find.text('Sí, suprimir sus datos'));
        expect(gateway.suppressed, ['camila']);
        // La ficha se cierra, y ya no sale en la lista.
        expect(find.byType(ClientRecordView), findsNothing);
        expect(find.text('Camila Paredes Ríos'), findsNothing);
        expect(find.text('Datos suprimidos.'), findsOneWidget);
      });

      testWidgets('no se suprimen mientras le quede algo pendiente', (
        tester,
      ) async {
        await openMaintenance(tester);
        const pending = {
          ClientsFailureReason.openAppointments:
              'Tiene citas sin terminar. Cancélalas o ciérralas antes de suprimir '
              'sus datos.',
          ClientsFailureReason.onWaitlist:
              'Sigue en la lista de espera. Hay que quitar su espera antes de '
              'suprimir sus datos.',
          ClientsFailureReason.hasCredit:
              'Tiene saldo a favor. Hay que devolvérselo antes de suprimir sus '
              'datos.',
        };
        for (final MapEntry(key: reason, value: message) in pending.entries) {
          await press(
            tester,
            find.widgetWithText(OutlinedButton, 'Suprimir sus datos'),
          );
          gateway.failure = ClientsFailure(reason);
          await press(tester, find.text('Sí, suprimir sus datos'));
          expect(find.text(message), findsOneWidget);
          // La ficha sigue abierta, con sus datos.
          expect(find.byType(ClientRecordView), findsOneWidget);
        }
        expect(gateway.suppressed, isEmpty);
      });

      testWidgets('quien no es administradora no ve el mantenimiento', (
        tester,
      ) async {
        await pumpClients(tester);
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('LO QUE HA AUTORIZADO'),
          300,
          scrollable: recordScroll(),
        );
        await tester.drag(recordScroll(), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(find.text('LO QUE HA AUTORIZADO'), findsOneWidget);
        expect(find.text('MANTENIMIENTO Y DERECHOS'), findsNothing);
        expect(find.text('Mantenimiento y derechos'), findsNothing);
      });

      testWidgets('fusionar propone la ficha con su mismo teléfono', (
        tester,
      ) async {
        await openMaintenance(
          tester,
          setup: (gateway) => gateway.clients.add(twin),
        );
        await press(tester, find.text('Buscar la otra ficha'));
        expect(find.byType(ClientMergeView), findsOneWidget);
        expect(find.text('CON SU MISMO TELÉFONO'), findsOneWidget);
        // Ella misma no se propone.
        await tester.tap(find.text('Camila Paredes · +51 987 654 321'));
        await tester.pumpAndSettle();

        expect(find.text('SE CONSERVA'), findsOneWidget);
        expect(find.text('SE ABSORBE Y DEJA DE USARSE'), findsOneWidget);
        expect(find.text('+51 987 654 321 · DNI 45678912'), findsOneWidget);
        expect(find.text('+51 987 654 321 · sin documento'), findsOneWidget);
        // Comparten teléfono: no se pierde ninguno.
        expect(find.textContaining('de la otra no se guarda'), findsNothing);

        // Si no sale, se dice y se sigue donde se estaba.
        gateway.failure = const ClientsFailure(ClientsFailureReason.unexpected);
        await tester.tap(find.text('Fusionar las fichas'));
        await tester.pumpAndSettle();
        expect(
          find.text('No se han podido fusionar las fichas.'),
          findsOneWidget,
        );
        expect(gateway.merges, isEmpty);

        await tester.tap(find.text('Fusionar las fichas'));
        await tester.pumpAndSettle();
        expect(gateway.merges.single, (
          keepId: 'camila',
          duplicateId: 'camila2',
        ));
        expect(find.byType(ClientMergeView), findsNothing);
        expect(
          tester
              .widget<ClientRecordView>(find.byType(ClientRecordView))
              .clientId,
          'camila',
        );
        expect(find.text('Fichas fusionadas.'), findsOneWidget);
      });

      testWidgets('se busca la otra ficha y se puede conservar esa', (
        tester,
      ) async {
        await openMaintenance(tester);
        await press(tester, find.text('Buscar la otra ficha'));
        expect(
          find.text('Escribe el nombre o el teléfono de la otra ficha.'),
          findsOneWidget,
        );

        await tester.enterText(
          find.descendant(
            of: find.byType(ClientMergeView),
            matching: find.byType(TextField),
          ),
          'paredes',
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        // Sale Mariana, y no la propia Camila.
        expect(
          find.text('Camila Paredes Ríos · +51 987 654 321 · 45678912'),
          findsNothing,
        );
        await tester.tap(find.text('Mariana Paredes Luna · +51 955 120 334'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            'El teléfono +51 955 120 334 de la otra no se guarda.',
          ),
          findsOneWidget,
        );

        // Los datos buenos son los de la otra: se conserva esa.
        await tester.tap(find.text('Conservar la otra'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            'El teléfono +51 987 654 321 de la otra no se guarda.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Fusionar las fichas'));
        await tester.pumpAndSettle();
        expect(gateway.merges.single, (
          keepId: 'mariana',
          duplicateId: 'camila',
        ));
        // Queda a la vista la que se ha conservado.
        expect(
          tester
              .widget<ClientRecordView>(find.byType(ClientRecordView))
              .clientId,
          'mariana',
        );
      });

      testWidgets('de la comparación se vuelve a elegir otra, o se sale', (
        tester,
      ) async {
        await openMaintenance(
          tester,
          setup: (gateway) => gateway.clients.add(twin),
        );
        await press(tester, find.text('Buscar la otra ficha'));
        await tester.tap(find.text('Camila Paredes · +51 987 654 321'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Elegir otra ficha'));
        await tester.pumpAndSettle();
        expect(find.text('CON SU MISMO TELÉFONO'), findsOneWidget);

        await tester.tap(find.byTooltip('Cerrar sin fusionar'));
        await tester.pumpAndSettle();
        expect(find.byType(ClientMergeView), findsNothing);
        expect(gateway.merges, isEmpty);
      });
    });
  });
}

/// La etiqueta de estado con ese texto; dentro de un bloque, si se dice.
Finder statusTag(String label, {Type? within}) {
  final tag = find.widgetWithText(StatusTag, label);
  return within == null
      ? tag
      : find.descendant(of: find.byType(within), matching: tag);
}

/// El tono de esa etiqueta, que tiene que ser una sola.
StatusTone toneOf(WidgetTester tester, String label, {Type? within}) =>
    tester.widget<StatusTag>(statusTag(label, within: within)).tone;
