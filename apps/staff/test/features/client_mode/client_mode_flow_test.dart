import 'package:embed_staff/features/client_mode/application/client_mode_ports.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_mode_failure.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_step.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_visit.dart';
import 'package:embed_staff/features/client_mode/presentation/client_mode_flow.dart';
import 'package:embed_staff/features/client_mode/presentation/widgets/question_field.dart';
import 'package:embed_staff/features/client_mode/presentation/widgets/signature_pad.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../support/app_harness.dart';
import 'support/client_mode_fakes.dart';

/// Las pantallas del modo clienta, con un servidor de mentira.
void main() {
  setUpAll(loadAppFonts);

  const sun = '¿Has tomado el sol en los últimos 15 días? *';

  late FakeClientModeGateway gateway;
  var returned = 0;

  Future<void> pumpClientMode(
    WidgetTester tester, {
    void Function(FakeClientModeGateway gateway)? setup,
  }) async {
    useTabletScreen(tester);
    gateway = FakeClientModeGateway();
    setup?.call(gateway);
    returned = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [clientModeGatewayProvider.overrideWithValue(gateway)],
        child: inApp(
          ClientModeFlow(
            appointmentId: FakeClientModeGateway.appointmentId,
            clientId: FakeClientModeGateway.clientId,
            centerName: 'Estética Lumière',
            onReturn: () => returned++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Una respuesta de una pregunta concreta: «Sí» y «No» salen en varias.
  Finder answerOf(String question, String answer) => find.descendant(
    of: find.widgetWithText(QuestionField, question),
    matching: find.text(answer),
  );

  Future<void> tapText(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  /// Traza una firma en el recuadro.
  Future<void> sign(WidgetTester tester) async {
    await tester.drag(find.byType(SignaturePad), const Offset(120, 40));
    await tester.pump();
  }

  /// Toca un botón que saca la firma como imagen, cosa que no ocurre en el reloj de
  /// mentira de los tests: se espera a que la reciba el servidor.
  Future<void> tapAndWaitForSignature(WidgetTester tester, String label) async {
    await tester.runAsync(() async {
      await tester.tap(find.text(label));
      for (var i = 0; i < 200 && gateway.signature == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
  }

  testWidgets(
    'la clienta pasa por tres pantallas, firma una vez y devuelve la tablet',
    (tester) async {
      await pumpClientMode(tester);

      // Sus datos y sus fotos: lo primero que ve, y se la saluda. Son dos decisiones y
      // ninguna viene marcada: sin responder a las dos no se sigue.
      expect(find.text('ESTÉTICA LUMIÈRE'), findsOneWidget);
      expect(find.text('Paso 1 de 3'), findsOneWidget);
      expect(find.text('Hola, Camila'), findsOneWidget);
      expect(
        find.text('Antes de empezar, unas preguntas sobre tus datos.'),
        findsOneWidget,
      );
      expect(find.textContaining('guarda tus datos'), findsOneWidget);
      // Un texto que cabe entero no ofrece abrirse.
      expect(find.text('Leer entera'), findsNothing);
      await tapText(tester, 'Continuar');
      expect(gateway.saved, isEmpty);
      await tapText(tester, 'Acepto');
      expect(
        find.text('Elige una respuesta en cada una para continuar.'),
        findsOneWidget,
      );
      await tapText(tester, 'Continuar');
      expect(gateway.saved, isEmpty);
      // Las fotos se rechazan sin rechazar lo demás.
      await tapText(tester, 'No');
      await tapText(tester, 'Continuar');
      expect(gateway.saved, ['privacy:true', 'photos:false']);

      // Cuestionario: ve lo que contó, sin la pregunta que el centro ya quitó.
      expect(find.text('Paso 2 de 3'), findsOneWidget);
      expect(find.text('Hola, Camila'), findsNothing);
      expect(find.text('Ibuprofeno, a veces'), findsOneWidget);
      expect(find.text('Seca'), findsOneWidget);
      expect(
        find.text('PARA TU SESIÓN DE HOY · LÁSER · PIERNAS'),
        findsOneWidget,
      );

      // Sin responder la pregunta obligatoria del láser no puede seguir.
      await tapText(tester, 'No, todo sigue igual');
      expect(gateway.saved, hasLength(2));

      await tester.tap(answerOf(sun, 'No'));
      await tester.pump();
      await tapText(tester, 'No, todo sigue igual');
      expect(gateway.saved.last, 'confirm');
      expect(gateway.treatments, {
        'linea-laser': {'sun': 'NO'},
      });

      // Revisa y firma: la lista de lo que firma. El cuestionario, que solo ha confirmado,
      // no está; el consentimiento se abre para leerlo entero.
      expect(find.text('Paso 3 de 3'), findsOneWidget);
      expect(find.text('Revisa y firma.'), findsOneWidget);
      expect(find.text('Tu cuestionario de salud'), findsNothing);
      expect(find.text('Consentimiento informado'), findsOneWidget);
      expect(find.text('Láser · Piernas'), findsOneWidget);
      expect(find.textContaining('declaro que Marta Díaz'), findsNothing);
      await tapText(tester, 'Leer');
      expect(find.textContaining('declaro que Marta Díaz'), findsOneWidget);
      expect(find.byType(SignaturePad), findsNothing);
      await tapText(tester, 'Volver');

      // Sin firma no se puede terminar.
      expect(find.text('Camila Paredes Ríos'), findsOneWidget);
      await tapText(tester, 'Firmar y terminar');
      expect(gateway.saved.last, 'confirm');

      await sign(tester);
      await tapAndWaitForSignature(tester, 'Firmar y terminar');
      expect(gateway.saved.last, 'consent:linea-laser');
      // La firma viaja como imagen PNG.
      expect(gateway.signature!.sublist(1, 4), 'PNG'.codeUnits);

      // Final: no hay nada más que tocar que devolver la tablet.
      expect(find.text('Gracias, Camila'), findsOneWidget);
      expect(
        find.text(
          'Ya está todo. Devuelve la tablet a quien te está atendiendo.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Soy del personal'));
      expect(returned, 1);
    },
  );

  testWidgets(
    'si algo ha cambiado, rellena el cuestionario entero, lo repasa y lo firma al final',
    (tester) async {
      await pumpClientMode(
        tester,
        setup: (gateway) => gateway.visit = const ClientVisit(
          clientName: 'Camila Paredes Ríos',
          minor: false,
          questionnaire: questionnaireStep,
        ),
      );
      // Con su cuestionario vigente no habría nada que firmar: es una sola pantalla.
      expect(find.text('Paso 1 de 1'), findsOneWidget);

      await tapText(tester, 'Sí, quiero cambiar algo');
      expect(find.text('Paso 1 de 2'), findsOneWidget);
      expect(find.text('Cuéntanos sobre tu salud.'), findsOneWidget);
      expect(find.text('¿Estás embarazada? *'), findsOneWidget);
      // Lo que contó la última vez ya está puesto, y aquí no se firma.
      expect(find.text('Ibuprofeno, a veces'), findsOneWidget);
      expect(find.byType(SignaturePad), findsNothing);

      await tester.tap(answerOf('¿Cómo es tu piel?', 'Mixta'));
      await tester.pump();
      // Sin la obligatoria del láser no sigue.
      await tapText(tester, 'Continuar');
      expect(find.text('Paso 1 de 2'), findsOneWidget);
      await tester.ensureVisible(answerOf(sun, 'Sí'));
      await tester.pump();
      await tester.tap(answerOf(sun, 'Sí'));
      await tester.pump();
      await tapText(tester, 'Continuar');

      // Nada se guarda hasta la firma. Antes puede repasar lo que ha respondido.
      expect(gateway.saved, isEmpty);
      expect(find.text('Paso 2 de 2'), findsOneWidget);
      expect(find.text('Tu cuestionario de salud'), findsOneWidget);
      expect(find.text('4 respuestas'), findsOneWidget);
      await tapText(tester, 'Ver');
      expect(find.text('Mixta'), findsOneWidget);
      expect(
        find.text('¿Has tomado el sol en los últimos 15 días?'),
        findsOneWidget,
      );

      // Y volver a cambiar algo: lo demás sigue como lo dejó.
      await tapText(tester, 'Cambiar respuestas');
      expect(find.text('Paso 1 de 2'), findsOneWidget);
      await tester.tap(answerOf('¿Cómo es tu piel?', 'Grasa'));
      await tester.pump();
      await tapText(tester, 'Continuar');

      await tapText(tester, 'Firmar y terminar');
      expect(gateway.saved, isEmpty);
      await sign(tester);
      await tapAndWaitForSignature(tester, 'Firmar y terminar');

      expect(gateway.saved, ['submit']);
      expect(gateway.answers, {
        'pregnancy': 'NO',
        'skin': 'Grasa',
        'medication': 'Ibuprofeno, a veces',
      });
      expect(gateway.treatments, {
        'linea-laser': {'sun': 'YES'},
      });
      expect(find.text('Gracias, Camila'), findsOneWidget);
    },
  );

  testWidgets(
    'dos servicios con el mismo consentimiento salen como uno y se firman con la misma firma',
    (tester) async {
      await pumpClientMode(
        tester,
        setup: (gateway) => gateway.visit = const ClientVisit(
          clientName: 'Camila Paredes Ríos',
          minor: false,
          consents: [laserConsent, armpitsConsent],
        ),
      );

      // Es su única pantalla: se la saluda aquí.
      expect(find.text('Paso 1 de 1'), findsOneWidget);
      expect(find.text('Hola, Camila'), findsOneWidget);
      expect(find.text('Consentimiento informado'), findsOneWidget);
      expect(find.text('Láser · Piernas, Láser · Axilas'), findsOneWidget);

      // Al abrirlo se lee el de cada servicio, entero.
      await tapText(tester, 'Leer');
      expect(find.text('LÁSER · PIERNAS'), findsOneWidget);
      expect(find.text('LÁSER · AXILAS'), findsOneWidget);
      expect(find.textContaining('el láser de axilas'), findsOneWidget);
      await tapText(tester, 'Volver');

      await sign(tester);
      await tapAndWaitForSignature(tester, 'Firmar y terminar');

      expect(gateway.saved, ['consent:linea-laser', 'consent:linea-axilas']);
      expect(gateway.signatures, hasLength(2));
      expect(gateway.signatures.first, gateway.signatures.last);
      expect(find.text('Gracias, Camila'), findsOneWidget);
    },
  );

  testWidgets(
    'una política larga se resume y se abre entera sin perder lo respondido',
    (tester) async {
      final long = List.filled(
        40,
        'Estética Lumière trata tus datos para atenderte y gestionar tus citas.',
      ).join(' ');
      await pumpClientMode(
        tester,
        setup: (gateway) => gateway.visit = ClientVisit(
          clientName: 'Camila Paredes Ríos',
          minor: false,
          permissions: PermissionsStep(privacyText: long, asksPhotos: true),
        ),
      );

      await tapText(tester, 'Sí');
      await tapText(tester, 'Leer entera');
      expect(find.text('Política de privacidad'), findsOneWidget);
      expect(find.text('Acepto'), findsNothing);
      await tapText(tester, 'Volver');

      await tapText(tester, 'Acepto');
      await tapText(tester, 'Continuar');
      expect(gateway.saved, ['privacy:true', 'photos:true']);
      // No había nada que firmar: ya está.
      expect(find.text('Gracias, Camila'), findsOneWidget);
    },
  );

  testWidgets(
    'con el teclado en pantalla la pantalla se desliza, no se descuadra',
    (tester) async {
      await pumpClientMode(
        tester,
        setup: (gateway) => gateway.visit = const ClientVisit(
          clientName: 'Camila Paredes Ríos',
          minor: true,
          questionnaire: questionnaireStep,
        ),
      );
      // El teclado ocupa casi la mitad de la tablet. Un descuadre haría fallar el test.
      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Documento de identidad'),
        'DNI 40112233',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre y apellidos'),
        'Rosa Paredes Luna',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continuar'));
      await tapText(tester, 'Continuar');

      // El cuestionario entero y, después, las dos firmas también caben deslizando.
      await tester.ensureVisible(find.text('Sí, quiero cambiar algo'));
      await tapText(tester, 'Sí, quiero cambiar algo');
      await tester.ensureVisible(answerOf(sun, 'No'));
      await tester.pump();
      await tester.tap(answerOf(sun, 'No'));
      await tester.pump();
      await tester.ensureVisible(find.text('Continuar'));
      await tapText(tester, 'Continuar');
      expect(find.byType(SignaturePad), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'lo opcional se le pregunta con un sí o un no, sin nada marcado, y hay que responder',
    (tester) async {
      await pumpClientMode(
        tester,
        setup: (gateway) => gateway.visit = const ClientVisit(
          clientName: 'Camila Paredes Ríos',
          minor: false,
          permissions: PermissionsStep(
            privacyText: privacyText,
            marketingText: marketingText,
            publicityText: publicityText,
          ),
        ),
      );
      // La fila de esa pregunta es su antepasado más cercano: ahí están sus dos respuestas.
      Finder answerTo(String question, String answer) => find.descendant(
        of: find
            .ancestor(of: find.text(question), matching: find.byType(Row))
            .first,
        matching: find.widgetWithText(OptionButton, answer),
      );
      const news = '¿Quieres recibir nuestras novedades y promociones?';
      const image = '¿Nos dejas publicar tu imagen en redes y publicidad?';

      expect(find.text(news), findsOneWidget);
      expect(find.text(image), findsOneWidget);
      // Lo que publica el centro de cada cosa, a la vista.
      expect(find.textContaining('novedades del centro'), findsOneWidget);
      expect(
        find.textContaining('tu cita es la misma respondas lo que respondas'),
        findsOneWidget,
      );
      for (final answer in ['Sí', 'No']) {
        expect(
          tester.widget<OptionButton>(answerTo(news, answer)).selected,
          isFalse,
        );
      }

      // Con la privacidad aceptada y una de las dos sin responder, no se sigue.
      await tapText(tester, 'Acepto');
      await tester.tap(answerTo(news, 'No'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Continuar');
      expect(gateway.saved, isEmpty);

      await tester.ensureVisible(answerTo(image, 'Sí'));
      await tester.tap(answerTo(image, 'Sí'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Continuar');

      expect(gateway.saved, [
        'privacy:true',
        'marketing:false',
        'publicity:true',
      ]);
    },
  );

  testWidgets('a quien solo le falta lo opcional se le pregunta solo eso', (
    tester,
  ) async {
    await pumpClientMode(
      tester,
      setup: (gateway) => gateway.visit = const ClientVisit(
        clientName: 'Camila Paredes Ríos',
        minor: false,
        permissions: PermissionsStep(
          marketingText: 'Te escribimos con novedades.',
        ),
        consents: [laserConsent],
      ),
    );

    expect(find.text('Antes de empezar, una pregunta rápida.'), findsOneWidget);
    expect(find.text('Acepto'), findsNothing);
    expect(
      find.text('¿Nos dejas publicar tu imagen en redes y publicidad?'),
      findsNothing,
    );
    await tapText(tester, 'Continuar');
    expect(find.text('Elige una respuesta para continuar.'), findsOneWidget);
    await tapText(tester, 'Sí');
    await tapText(tester, 'Continuar');

    expect(gateway.saved, ['marketing:true']);
    expect(find.text('Paso 2 de 2'), findsOneWidget);
  });

  testWidgets('si no acepta la privacidad, se le pide que devuelva la tablet', (
    tester,
  ) async {
    await pumpClientMode(tester);

    await tapText(tester, 'Sí');
    await tapText(tester, 'No acepto');
    expect(
      find.text('Si no la aceptas, coméntalo en recepción antes de seguir.'),
      findsOneWidget,
    );
    await tapText(tester, 'Continuar');

    // Lo de las fotos no se guarda: sin la privacidad no cuenta.
    expect(gateway.saved, ['privacy:false']);
    expect(find.text('Gracias, Camila'), findsOneWidget);
    expect(find.textContaining('Ya está todo'), findsNothing);
    expect(find.textContaining('coméntale lo que necesites'), findsOneWidget);
  });

  testWidgets('puede devolver la tablet en cualquier momento', (tester) async {
    await pumpClientMode(tester);

    await tester.tap(find.text('Devolver la tablet al personal'));

    expect(returned, 1);
    expect(gateway.saved, isEmpty);
  });

  testWidgets('si no se puede guardar, lo dice y sigue en la misma pantalla', (
    tester,
  ) async {
    await pumpClientMode(tester);
    gateway.saveFailure = const ClientModeFailure(
      ClientModeFailureReason.unexpected,
    );

    await tapText(tester, 'Acepto');
    await tapText(tester, 'Sí');
    await tapText(tester, 'Continuar');

    expect(
      find.text('No se ha podido guardar. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect(find.text('Paso 1 de 3'), findsOneWidget);

    await tapText(tester, 'Continuar');
    expect(find.text('Paso 2 de 3'), findsOneWidget);
  });

  testWidgets(
    'si a su ficha le faltan datos para firmar, se dice y no se da por firmado',
    (tester) async {
      await pumpClientMode(tester);
      gateway.saveFailure = const ClientModeFailure(
        ClientModeFailureReason.recordIncomplete,
      );

      await tapText(tester, 'Acepto');
      await tapText(tester, 'Sí');
      await tapText(tester, 'Continuar');

      expect(
        find.text(
          'Antes de firmar hay que completar tus datos en recepción. '
          'Devuelve la tablet, por favor.',
        ),
        findsOneWidget,
      );
      expect(find.text('Paso 1 de 3'), findsOneWidget);
    },
  );

  testWidgets('lo que ya se guardó no se deja cambiar al reintentar', (
    tester,
  ) async {
    await pumpClientMode(tester);
    gateway.failuresOn['photos'] = const ClientModeFailure(
      ClientModeFailureReason.unreachable,
    );

    await tapText(tester, 'Acepto');
    await tapText(tester, 'Sí');
    await tapText(tester, 'Continuar');
    expect(gateway.saved, ['privacy:true']);
    expect(find.text('Paso 1 de 3'), findsOneWidget);

    // La privacidad ya está aceptada y guardada: tocar «No acepto» no hace nada.
    await tapText(tester, 'No acepto');
    await tapText(tester, 'Continuar');

    expect(gateway.saved, ['privacy:true', 'photos:true']);
    expect(find.text('Paso 2 de 3'), findsOneWidget);
  });

  testWidgets('con una menor de edad firma también quien la acompaña', (
    tester,
  ) async {
    await pumpClientMode(
      tester,
      setup: (gateway) => gateway.visit = const ClientVisit(
        clientName: 'Camila Paredes Ríos',
        minor: true,
        permissions: PermissionsStep(privacyText: privacyText),
        consents: [laserConsent],
      ),
    );

    // Lo primero: quién la acompaña. Sin sus dos datos no se sigue.
    expect(find.text('Paso 1 de 3'), findsOneWidget);
    expect(find.text('Camila es menor de edad'), findsOneWidget);
    expect(find.text('Acepto'), findsNothing);
    await tapText(tester, 'Continuar');
    expect(find.text('Paso 1 de 3'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nombre y apellidos'),
      ' Rosa Paredes Luna ',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Documento de identidad'),
      'DNI 40112233',
    );
    await tester.pump();
    await tapText(tester, 'Continuar');

    // Solo le faltaba la privacidad: de las fotos no se le pregunta. Cada respuesta
    // lleva ya a quien la acompaña.
    expect(find.text('Paso 2 de 3'), findsOneWidget);
    expect(
      find.text('Antes de empezar, lee cómo cuidamos tus datos.'),
      findsOneWidget,
    );
    expect(find.text('¿Nos dejas hacer fotos de tus sesiones?'), findsNothing);
    await tapText(tester, 'Acepto');
    await tapText(tester, 'Continuar');
    expect(gateway.saved, ['privacy:true']);
    expect(gateway.guardians.single?.name, 'Rosa Paredes Luna');
    expect(gateway.guardians.single?.document, 'DNI 40112233');

    // Al final firman las dos: con una sola firma no se entrega.
    expect(find.text('FIRMA DE CAMILA'), findsOneWidget);
    expect(find.text('FIRMA DE ROSA PAREDES LUNA'), findsOneWidget);
    expect(find.byType(SignaturePad), findsNWidgets(2));
    await tester.drag(find.byType(SignaturePad).first, const Offset(120, 30));
    await tester.pump();
    await tapText(tester, 'Firmar y terminar');
    expect(gateway.saved, ['privacy:true']);

    await tester.drag(find.byType(SignaturePad).last, const Offset(120, 30));
    await tester.pump();
    await tapAndWaitForSignature(tester, 'Firmar y terminar');

    expect(gateway.saved.last, 'consent:linea-laser');
    expect(gateway.guardians.last?.name, 'Rosa Paredes Luna');
    expect(gateway.signature!.sublist(1, 4), 'PNG'.codeUnits);
    expect(gateway.guardianSignature!.sublist(1, 4), 'PNG'.codeUnits);
    expect(find.text('Gracias, Camila'), findsOneWidget);
  });

  testWidgets('si no se puede preparar, el personal reintenta o vuelve', (
    tester,
  ) async {
    await pumpClientMode(
      tester,
      setup: (gateway) => gateway.loadFailure = const ClientModeFailure(
        ClientModeFailureReason.unexpected,
      ),
    );
    expect(find.text('No se ha podido preparar la tablet.'), findsOneWidget);

    await tapText(tester, 'Reintentar');

    expect(find.text('Hola, Camila'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets(
    'si no se puede preparar, volver a la agenda también pide el PIN',
    (tester) async {
      await pumpClientMode(
        tester,
        setup: (gateway) => gateway.loadFailure = const ClientModeFailure(
          ClientModeFailureReason.unexpected,
        ),
      );

      await tapText(tester, 'Volver a la agenda');

      // La tablet ha podido cambiar de manos mientras cargaba: se sale bloqueando.
      expect(returned, 1);
    },
  );
}
