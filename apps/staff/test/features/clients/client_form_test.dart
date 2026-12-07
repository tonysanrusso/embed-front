import 'package:embed_staff/core/phone/phone_prefix.dart';
import 'package:embed_staff/core/ui/pdf/pdf_view.dart';
import 'package:embed_staff/features/clients/application/clients_ports.dart';
import 'package:embed_staff/features/clients/domain/model/client_draft.dart';
import 'package:embed_staff/features/clients/domain/model/clients_failure.dart';
import 'package:embed_staff/features/clients/domain/model/clients_viewer.dart';
import 'package:embed_staff/features/clients/presentation/clients_screen.dart';
import 'package:embed_staff/features/clients/presentation/widgets/client_form_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import 'support/clients_fakes.dart';

/// Dar de alta una clienta y rectificar sus datos, con un servidor de mentira.
void main() {
  setUpAll(loadAppFonts);

  group('los datos tal como se guardan', () {
    test('se recortan, y lo vacío no se envía', () {
      final draft = ClientDraft(
        fullName: '  Rocío Paredes Vega ',
        phone: '+51 944-781 (206)',
        email: '  ',
        documentType: 'DNI',
        documentNumber: ' 70112233 ',
        internalNotes: '',
      );

      expect(draft.fullName, 'Rocío Paredes Vega');
      expect(draft.phone, '+51944781206');
      expect(draft.email, isNull);
      expect(draft.documentNumber, '70112233');
      expect(draft.internalNotes, isNull);
      expect(draft.nameMissing, isFalse);
      expect(draft.phoneInvalid, isFalse);
      expect(draft.emailInvalid, isFalse);
    });

    test('el tipo de documento no va sin su número', () {
      final draft = ClientDraft(
        fullName: 'Rocío',
        phone: '+51944781206',
        documentType: 'DNI',
        documentNumber: ' ',
      );

      expect(draft.documentType, isNull);
      expect(draft.documentNumber, isNull);
    });

    test('hace falta el nombre, un teléfono con prefijo y un correo que lo parezca', () {
      ClientDraft with_({
        String name = 'Rocío',
        String phone = '+51944781206',
        String? email,
      }) => ClientDraft(fullName: name, phone: phone, email: email);

      expect(with_(name: '  ').nameMissing, isTrue);
      expect(with_(phone: '944781206').phoneInvalid, isTrue);
      expect(with_(phone: '+51').phoneInvalid, isTrue);
      expect(with_(email: 'rocio@').emailInvalid, isTrue);
      expect(with_(email: 'rocio@correo.pe').emailInvalid, isFalse);
      expect(with_().emailInvalid, isFalse);
    });
  });

  group('el formulario', () {
    late FakeClientsGateway gateway;

    /// Las veces que se ha pedido ir a la copia de los datos.
    var seenExports = 0;

    Future<void> pumpClients(
      WidgetTester tester, {
      bool frontDesk = true,
      String phonePrefix = '',
    }) async {
      useTabletScreen(tester);
      gateway = FakeClientsGateway();
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [
            phonePrefixProvider.overrideWithValue(phonePrefix),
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
                admin: false,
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
    }

    Finder field(String label) => find.widgetWithText(TextField, label);

    /// Un texto del formulario, y no de la ficha que queda debajo.
    Finder inForm(String text) => find.descendant(
      of: find.byType(ClientFormView),
      matching: find.text(text),
    );

    testWidgets(
      'con el teclado en pantalla, al guardar se lleva a la vista el dato que está mal',
      (tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Nueva clienta'));
        await tester.pumpAndSettle();
        await tester.enterText(field('Nombre y apellidos'), 'Zoe Luna Ramos');
        await tester.enterText(field('Teléfono'), '+51900000001');
        // La fecha, de corrido, como sale del teclado de números: las barras se ponen solas.
        await tester.enterText(field('Fecha de nacimiento'), '31021990');
        expect(find.text('31/02/1990'), findsOneWidget);

        // El teclado ocupa media tablet, y el formulario está deslizado hasta su botón.
        tester.view.physicalSize = const Size(1280, 460);
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ClientFormView), const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(field('Fecha de nacimiento').hitTestable(), findsNothing);
        await tester.tap(find.text('Guardar clienta'));
        await tester.pumpAndSettle();

        // No se guarda, y el aviso no queda escondido arriba: se ve, con el cursor en él.
        expect(gateway.saved, isEmpty);
        expect(find.text('Esa fecha no existe.').hitTestable(), findsOneWidget);
        expect(
          tester
              .widget<TextField>(field('Fecha de nacimiento'))
              .focusNode
              ?.hasFocus,
          isTrue,
        );

        // Y si lo que está mal es otro dato que el que se estaba escribiendo, el cursor
        // pasa a él: el primero, en el orden en que se leen.
        await tester.enterText(field('Fecha de nacimiento'), '03071990');
        await tester.enterText(field('Nombre y apellidos'), '');
        await tester.enterText(field('Correo'), 'zoe@');
        await tester.drag(find.byType(ClientFormView), const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(field('Nombre y apellidos').hitTestable(), findsNothing);
        await tester.tap(find.text('Guardar clienta'));
        await tester.pumpAndSettle();

        expect(gateway.saved, isEmpty);
        expect(find.text('Escribe su nombre.').hitTestable(), findsOneWidget);
        expect(
          tester
              .widget<TextField>(field('Nombre y apellidos'))
              .focusNode
              ?.hasFocus,
          isTrue,
        );
      },
    );

    testWidgets(
      'el teléfono se escribe sin prefijo: se le pone el del país del centro',
      (tester) async {
        await pumpClients(tester, phonePrefix: '+51');
        await tester.tap(find.text('Nueva clienta'));
        await tester.pumpAndSettle();
        await tester.enterText(field('Nombre y apellidos'), 'Zoe Luna Ramos');
        await tester.enterText(field('Teléfono'), '900 000 001');
        await tester.tap(find.text('Guardar clienta'));
        await tester.pumpAndSettle();

        expect(gateway.saved.single.draft.phone, '+51900000001');
      },
    );

    testWidgets(
      'un documento que son solo cifras se escribe con el teclado numérico',
      (tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Nueva clienta'));
        await tester.pumpAndSettle();

        TextInputType? keyboard() =>
            tester.widget<TextField>(field('Número de documento')).keyboardType;

        // El DNI, que es el que sale elegido, son ocho cifras.
        expect(keyboard(), TextInputType.number);
        await tester.ensureVisible(find.text('Carné de extranjería'));
        await tester.tap(find.text('Carné de extranjería'));
        await tester.pump();
        expect(keyboard(), TextInputType.text);
      },
    );

    testWidgets('la fecha se puede escribir de corrido o con sus separadores', (
      tester,
    ) async {
      await pumpClients(tester);
      await tester.tap(find.text('Nueva clienta'));
      await tester.pumpAndSettle();
      String typed(String text) {
        tester.testTextInput.enterText(text);
        return tester
            .widget<TextField>(field('Fecha de nacimiento'))
            .controller!
            .text;
      }

      await tester.showKeyboard(field('Fecha de nacimiento'));
      expect(typed('14'), '14');
      expect(typed('140'), '14/0');
      expect(typed('14051994'), '14/05/1994');
      // No cabe más, y lo que no es de una fecha no entra.
      expect(typed('140519947'), '14/05/1994');
      expect(typed('14a'), '14');
      // A mano, con el separador que se prefiera.
      expect(typed('3-7-1990'), '3/7/1990');
      expect(typed('3.7 1990'), '3/7/1990');
      expect(typed('3//'), '3/');
      // Al borrar, la barra no se queda pegada.
      expect(typed('14/'), '14/');
      expect(typed('14'), '14');
    });

    testWidgets(
      'con el nombre y el teléfono basta, y lo siguiente es su ficha',
      (tester) async {
        await pumpClients(tester);

        await tester.tap(find.text('Nueva clienta'));
        await tester.pumpAndSettle();
        // Sin nada escrito no se guarda: se dice lo que falta.
        await tester.tap(find.text('Guardar clienta'));
        await tester.pumpAndSettle();
        expect(gateway.saved, isEmpty);
        expect(find.text('Escribe su nombre.'), findsOneWidget);
        expect(
          find.text(
            'No parece un teléfono. Si es de otro país, escríbelo con su prefijo: '
            '+34 600 000 000.',
          ),
          findsOneWidget,
        );

        await tester.enterText(field('Nombre y apellidos'), 'Zoe Luna Ramos');
        await tester.enterText(field('Teléfono'), '+51 900 000 001');
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await tester.tap(find.text('Guardar clienta'));
        await tester.pumpAndSettle();

        final saved = gateway.saved.single;
        expect(saved.id, isNull);
        expect(saved.draft.fullName, 'Zoe Luna Ramos');
        expect(saved.draft.phone, '+51900000001');
        expect(saved.draft.documentType, isNull);
        // Se abre su ficha, que avisa de que le faltan datos.
        expect(find.text('Clienta desde marzo de 2025'), findsOneWidget);
        expect(find.textContaining('le falta el documento'), findsOneWidget);

        // Y ya está en la lista.
        await tester.tap(find.byTooltip('Volver a Clientas'));
        await tester.pumpAndSettle();
        expect(find.text('6 CLIENTAS'), findsOneWidget);
      },
    );

    testWidgets(
      'si ya hay alguien con ese teléfono se avisa, y se puede abrir',
      (tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Nueva clienta'));
        await tester.pumpAndSettle();
        expect(find.text('¿YA TIENE FICHA?'), findsNothing);

        await tester.enterText(field('Teléfono'), '+51987654321');
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(find.text('¿YA TIENE FICHA?'), findsOneWidget);
        await tester.tap(find.text('Es la misma persona: abrir su ficha'));
        await tester.pumpAndSettle();

        // No se ha creado nadie: se ve la ficha de Camila.
        expect(gateway.saved, isEmpty);
        expect(find.text('DNI 45678912'), findsOneWidget);
        expect(find.text('Guardar clienta'), findsNothing);
      },
    );

    testWidgets(
      'rectificar parte de lo que hay y guarda el documento con su tipo',
      (tester) async {
        await pumpClients(tester);
        await tester.enterText(find.byType(TextField), 'mariana');
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mariana Paredes Luna'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Editar'));
        await tester.pumpAndSettle();
        expect(find.text('Guardar los cambios'), findsOneWidget);
        expect(
          tester
              .widget<TextField>(field('Nombre y apellidos'))
              .controller
              ?.text,
          'Mariana Paredes Luna',
        );
        // Al rectificar no se avisa de duplicados: es ella misma.
        expect(find.text('¿YA TIENE FICHA?'), findsNothing);

        await tester.tap(find.text('Carné de extranjería'));
        await tester.enterText(field('Número de documento'), 'x1234567');
        // Una fecha que no existe no se guarda.
        await tester.enterText(field('Fecha de nacimiento'), '31/02/1990');
        await tester.tap(find.text('Guardar los cambios'));
        await tester.pumpAndSettle();
        expect(gateway.saved, isEmpty);
        // Está bien escrita: lo que pasa es que ese día no existe.
        expect(find.text('Esa fecha no existe.'), findsOneWidget);
        // A medias, se dice cómo se escribe.
        await tester.enterText(field('Fecha de nacimiento'), '31/02');
        await tester.pump();
        expect(find.text('Escríbela así: 14/05/1994.'), findsOneWidget);

        await tester.enterText(field('Fecha de nacimiento'), '3/7/1990');
        await tester.tap(find.text('Guardar los cambios'));
        await tester.pumpAndSettle();

        final saved = gateway.saved.single;
        expect(saved.id, 'mariana');
        expect(saved.draft.documentType, 'CE');
        expect(saved.draft.documentNumber, 'x1234567');
        expect(saved.draft.birthDate, DateTime(1990, 7, 3));
        // De vuelta en su ficha, con lo nuevo y sin el aviso de que le faltan datos.
        expect(find.textContaining('3 de julio de 1990 · '), findsOneWidget);
        expect(find.textContaining('le falta el documento'), findsNothing);
      },
    );

    testWidgets(
      'si el número no vale para ese documento, lo dice en su campo',
      (tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Nueva clienta'));
        await tester.pumpAndSettle();
        await tester.enterText(field('Nombre y apellidos'), 'Zoe Luna Ramos');
        await tester.enterText(field('Teléfono'), '+51900000001');
        await tester.enterText(field('Número de documento'), '12');
        gateway.failure = const ClientsFailure(
          ClientsFailureReason.documentInvalid,
        );

        await tester.tap(find.text('Guardar clienta'));
        await tester.pumpAndSettle();

        expect(
          find.text('Ese número no vale para ese tipo de documento.'),
          findsOneWidget,
        );
        // Lo escrito sigue ahí para corregirlo.
        expect(find.text('Zoe Luna Ramos'), findsOneWidget);
        expect(find.text('Guardar clienta'), findsOneWidget);
      },
    );

    testWidgets(
      'las etiquetas se ponen y se quitan, y conserva las que ya tenía',
      (tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Editar'));
        await tester.pumpAndSettle();

        // Las del centro y, además, la suya, que el centro ya no ofrece.
        expect(find.text('ETIQUETAS'), findsOneWidget);
        for (final tag in ['VIP', 'Prefiere tardes', 'Piel sensible']) {
          expect(inForm(tag), findsOneWidget);
        }

        await tester.ensureVisible(inForm('VIP'));
        await tester.tap(inForm('VIP'));
        await tester.pump();
        await tester.ensureVisible(find.text('Guardar los cambios'));
        await tester.tap(find.text('Guardar los cambios'));
        await tester.pumpAndSettle();
        expect(gateway.saved.single.draft.tagIds, {'sensible', 'vip'});

        // Quitársela también se guarda.
        await tester.tap(find.text('Editar'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(inForm('Piel sensible'));
        await tester.tap(inForm('Piel sensible'));
        await tester.pump();
        await tester.ensureVisible(find.text('Guardar los cambios'));
        await tester.tap(find.text('Guardar los cambios'));
        await tester.pumpAndSettle();
        expect(gateway.saved.last.draft.tagIds, {'vip'});
      },
    );

    testWidgets('quien no lleva la recepción ni da de alta ni rectifica', (
      tester,
    ) async {
      await pumpClients(tester, frontDesk: false);
      expect(find.text('Nueva clienta'), findsNothing);

      await tester.tap(find.text('Camila Paredes Ríos'));
      await tester.pumpAndSettle();

      expect(find.text('DNI 45678912'), findsOneWidget);
      expect(find.text('Editar'), findsNothing);
    });

    testWidgets('con el teclado en pantalla el formulario no se descuadra', (
      tester,
    ) async {
      await pumpClients(tester);
      await tester.tap(find.text('Nueva clienta'));
      await tester.pumpAndSettle();

      tester.view.viewInsets = const FakeViewPadding(bottom: 340 * 1.0);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(field('Nombre y apellidos'), findsOneWidget);
    });

    group('una etiqueta nueva', () {
      Future<void> editCamila(WidgetTester tester) async {
        await pumpClients(tester);
        await tester.tap(find.text('Camila Paredes Ríos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Editar'));
        await tester.pumpAndSettle();
      }

      Future<void> press(WidgetTester tester, Finder button) async {
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      testWidgets('se crea ahí mismo y queda puesta', (tester) async {
        await editCamila(tester);
        // El campo no ocupa sitio hasta que se pide.
        expect(field('Etiqueta nueva'), findsNothing);
        await press(tester, inForm('Nueva etiqueta'));
        bool canCreate() =>
            tester
                .widget<OutlinedButton>(
                  find.widgetWithText(OutlinedButton, 'Crear y poner'),
                )
                .onPressed !=
            null;
        expect(canCreate(), isFalse);

        await tester.enterText(field('Etiqueta nueva'), ' Embarazada ');
        await tester.pump();
        expect(canCreate(), isTrue);
        await press(tester, find.text('Crear y poner'));

        // Ya es una más de las del centro, y ella la tiene puesta.
        expect(gateway.centerTags.last.name, 'Embarazada');
        expect(inForm('Embarazada'), findsOneWidget);
        expect(field('Etiqueta nueva'), findsNothing);
        await press(tester, find.text('Guardar los cambios'));
        expect(gateway.saved.single.draft.tagIds, {
          'sensible',
          gateway.centerTags.last.id,
        });
      });

      testWidgets('si ya hay una con ese nombre, lo dice', (tester) async {
        await editCamila(tester);
        await press(tester, inForm('Nueva etiqueta'));
        // «Piel sensible» existe aunque el centro ya no la ofrezca.
        await tester.enterText(field('Etiqueta nueva'), 'piel sensible');
        await tester.pump();
        await press(tester, find.text('Crear y poner'));
        expect(
          find.text(
            'Ya hay una etiqueta con ese nombre. Si dejó de ofrecerse, vuelve a '
            'ofrecerla desde «Etiquetas».',
          ),
          findsOneWidget,
        );
        expect(gateway.centerTags, hasLength(3));

        // Dejarlo cierra el campo y quita el aviso.
        await press(
          tester,
          find
              .descendant(
                of: find.byType(ClientFormView),
                matching: find.widgetWithText(TextButton, 'Cancelar'),
              )
              .first,
        );
        expect(field('Etiqueta nueva'), findsNothing);
        expect(find.textContaining('Ya hay una etiqueta'), findsNothing);
      });

      testWidgets('un centro sin etiquetas puede crear la primera', (
        tester,
      ) async {
        await pumpClients(tester);
        gateway.centerTags.clear();
        await tester.tap(find.text('Nueva clienta'));
        await tester.pumpAndSettle();
        expect(find.text('ETIQUETAS'), findsOneWidget);
        await press(tester, inForm('Nueva etiqueta'));
        await tester.enterText(field('Etiqueta nueva'), 'VIP');
        await tester.pump();
        await press(tester, find.text('Crear y poner'));
        expect(gateway.centerTags.single.name, 'VIP');
        expect(inForm('VIP'), findsOneWidget);
      });
    });
  });
}
