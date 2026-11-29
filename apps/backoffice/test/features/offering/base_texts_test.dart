import 'package:embed_backoffice/features/offering/application/offering_ports.dart';
import 'package:embed_backoffice/features/offering/domain/model/base_text.dart';
import 'package:embed_backoffice/features/offering/domain/model/offering_failure.dart';
import 'package:embed_backoffice/features/offering/presentation/base_texts_screen.dart';
import 'package:embed_shared/templates/template_content.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/fake_base_catalogs_gateway.dart';
import '../../support/fake_base_texts_gateway.dart';
import '../../support/panel_harness.dart';

const _laserBody =
    'Yo, {{client.fullName}}, declaro que he sido informada del tratamiento de '
    '{{service.name}}.';

BaseText _text(
  String id,
  TemplateKind kind,
  String name, {
  String body = '',
  List<TemplateQuestion> questions = const [],
  bool active = true,
  int version = 1,
}) => BaseText(
  id: id,
  kind: kind,
  name: name,
  active: active,
  version: version,
  content: TemplateContent(body: body, questions: questions),
  publishedOn: DateTime(2026, 11, 20, 9),
);

void main() {
  setUpAll(loadPanelFonts);

  late FakeBaseTextsGateway gateway;

  Future<void> open(WidgetTester tester) async {
    useDesktopScreen(tester);
    gateway = FakeBaseTextsGateway(
      texts: {
        'PE': [
          _text(
            'privacy',
            TemplateKind.privacyPolicy,
            'Política de privacidad',
            body: '{{center.name}} trata sus datos para atenderle.',
            version: 2,
          ),
          _text(
            'laser',
            TemplateKind.consent,
            'Depilación láser',
            body: _laserBody,
          ),
          _text(
            'radio',
            TemplateKind.consent,
            'Radiofrecuencia',
            body: 'Texto.',
            active: false,
          ),
          _text(
            'health',
            TemplateKind.healthQuestionnaire,
            'Cuestionario de salud',
            body: 'Sus respuestas nos ayudan.',
            questions: const [
              TemplateQuestion(
                id: 'pregnancy',
                text: '¿Está embarazada?',
                kind: AnswerKind.yesNo,
                alertOn: [TemplateQuestion.yes],
                required: true,
              ),
              TemplateQuestion(
                id: 'allergies',
                text: '¿Tiene alguna alergia?',
                kind: AnswerKind.text,
              ),
            ],
          ),
        ],
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          baseTextsGatewayProvider.overrideWithValue(gateway),
          baseCatalogsGatewayProvider.overrideWithValue(
            FakeBaseCatalogsGateway(),
          ),
        ],
        child: inPanel(const BaseTextsScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  bool enabled(WidgetTester tester, Finder button) =>
      tester.widget<ButtonStyleButton>(button).onPressed != null;

  Finder publishButton(int version) =>
      find.widgetWithText(FilledButton, 'Publicar la versión $version');

  testWidgets('salen por lo que son, con su versión, y el retirado apagado', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('POLÍTICA DE PRIVACIDAD'), findsOneWidget);
    expect(find.text('CONSENTIMIENTO'), findsOneWidget);
    expect(find.text('CUESTIONARIO DE SALUD'), findsOneWidget);
    // De lo que no hay ninguno no sale su rótulo.
    expect(find.text('FOTOS CLÍNICAS'), findsNothing);
    expect(find.text('Versión 2 · 20 nov 2026'), findsOneWidget);
    expect(find.text('Versión 1 · 20 nov 2026 · 2 preguntas'), findsOneWidget);
    expect(
      tester.widget<StatusTag>(find.widgetWithText(StatusTag, 'Retirado')).tone,
      StatusTone.inactive,
    );
    expect(
      tester.widget<Text>(find.text('Radiofrecuencia')).style?.color,
      AppColors.inkMuted,
    );
  });

  testWidgets(
    'un texto se cambia y se publica como versión nueva, confirmando',
    (tester) async {
      await open(tester);

      await tap(tester, find.text('Depilación láser'));
      expect(
        find.text(
          'Consentimiento · Perú · Versión 1, publicada el 20 nov 2026',
        ),
        findsOneWidget,
      );
      // Lo que se lee, con cada campo por su nombre.
      expect(
        find.textContaining('Yo, Nombre completo, declaro'),
        findsOneWidget,
      );
      // Sin cambios no hay nada que publicar.
      expect(enabled(tester, publishButton(2)), isFalse);

      await tester.enterText(
        field('Texto'),
        '$_laserBody Doy mi consentimiento.',
      );
      await tester.pump();
      await tap(tester, publishButton(2));

      expect(
        find.text('Publicar la versión 2 de «Depilación láser»'),
        findsOneWidget,
      );
      // Todavía no se ha publicado nada.
      expect(gateway.byName('Depilación láser').version, 1);

      await tap(tester, find.widgetWithText(FilledButton, 'Publicar'));

      final published = gateway.byName('Depilación láser');
      expect(published.version, 2);
      expect(published.content.body, '$_laserBody Doy mi consentimiento.');
      expect(published.content.questions, isEmpty);
      expect(find.text('Versión 2 publicada.'), findsOneWidget);
      expect(
        find.text(
          'Consentimiento · Perú · Versión 2, publicada el 21 nov 2026',
        ),
        findsOneWidget,
      );
      // Lo siguiente sería ya la tercera, y aún no hay nada que publicar.
      expect(enabled(tester, publishButton(3)), isFalse);
    },
  );

  testWidgets(
    'un campo se pone tocándolo, y «Deshacer» vuelve a lo publicado',
    (tester) async {
      await open(tester);
      await tap(tester, find.text('Depilación láser'));

      await tester.enterText(field('Texto'), 'Fecha: ');
      await tap(tester, find.text('Fecha'));
      expect(find.text('Fecha: {{date}}'), findsOneWidget);
      // Un consentimiento admite todos; lo que se acepta al registrarse, no.
      expect(find.text('Profesional'), findsOneWidget);

      await tap(tester, find.text('Deshacer'));
      expect(find.text(_laserBody), findsOneWidget);
      expect(enabled(tester, publishButton(2)), isFalse);
    },
  );

  testWidgets(
    'un cuestionario lleva preguntas, y sin ninguna completa no se publica',
    (tester) async {
      await open(tester);
      await tap(tester, find.text('Cuestionario de salud'));

      expect(find.text('1. ¿Está embarazada?'), findsOneWidget);
      expect(
        find.text('Sí o no · Obligatoria · Avisa si responde: Sí'),
        findsOneWidget,
      );
      expect(field('Introducción (opcional)'), findsOneWidget);

      await tap(tester, find.text('Añadir una pregunta'));
      // Recién añadida, sin escribir: así no se puede publicar.
      expect(find.text('Le falta el texto.'), findsNothing);
      expect(enabled(tester, publishButton(2)), isFalse);

      await tester.enterText(field('Pregunta 3'), '¿Toma algún medicamento?');
      await tester.pump();
      await tap(tester, find.text('Listo'));
      await tap(tester, publishButton(2));
      await tap(tester, find.widgetWithText(FilledButton, 'Publicar'));

      final questions = gateway
          .byName('Cuestionario de salud')
          .content
          .questions;
      expect(questions.map((question) => question.text), [
        '¿Está embarazada?',
        '¿Tiene alguna alergia?',
        '¿Toma algún medicamento?',
      ]);
      expect(questions.last.kind, AnswerKind.yesNo);
      // Las de antes conservan su identificador: con él se guardan las respuestas.
      expect(questions.first.id, 'pregnancy');
    },
  );

  testWidgets('el nombre y si se ofrece se guardan aparte', (tester) async {
    await open(tester);
    await tap(tester, find.text('Depilación láser'));
    final save = find.widgetWithText(OutlinedButton, 'Guardar');
    expect(enabled(tester, save), isFalse);

    await tester.enterText(field('Nombre'), 'Depilación láser diodo');
    await tester.pump();
    await tap(tester, find.byType(Switch));
    await tap(tester, save);

    final saved = gateway.byName('Depilación láser diodo');
    expect(saved.active, isFalse);
    // No es una versión nueva: lo que dice no ha cambiado.
    expect(saved.version, 1);
    expect(find.text('Guardado.'), findsOneWidget);
    expect(find.text('Depilación láser diodo'), findsNWidgets(2));
  });

  testWidgets('no puede haber dos de la misma clase con el mismo nombre', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Depilación láser'));

    await tester.enterText(field('Nombre'), 'radiofrecuencia');
    await tester.pump();
    await tap(tester, find.widgetWithText(OutlinedButton, 'Guardar'));

    expect(
      find.text('Ya hay otro texto de esa clase con ese nombre en ese país.'),
      findsOneWidget,
    );
    expect(gateway.byName('Depilación láser').version, 1);
  });

  testWidgets('uno nuevo pide qué es, su nombre y lo que dice', (tester) async {
    await open(tester);

    await tap(tester, find.widgetWithText(FilledButton, 'Nuevo texto'));
    final create = find.widgetWithText(
      FilledButton,
      'Crear y publicar la versión 1',
    );
    // Hasta decir qué es no hay dónde escribir.
    expect(create, findsNothing);

    await tap(tester, find.text('Fotos clínicas'));
    expect(enabled(tester, create), isFalse);
    // Lo que se acepta al registrarse no sabe de servicios ni de profesionales.
    expect(find.text('Servicio'), findsNothing);

    await tester.enterText(field('Nombre'), ' Fotos de seguimiento ');
    await tester.enterText(field('Texto'), 'Autorizo a {{center.name}}.');
    await tester.pump();
    await tap(tester, create);

    final created = gateway.byName('Fotos de seguimiento');
    expect(created.kind, TemplateKind.photoAuthorization);
    expect(created.version, 1);
    expect(created.content.body, 'Autorizo a {{center.name}}.');
    // Se vuelve a la lista, que ya lo trae en su grupo.
    expect(find.text('FOTOS CLÍNICAS'), findsOneWidget);
    expect(find.text('Versión 1 · 21 nov 2026'), findsOneWidget);
  });

  testWidgets('al salir con cambios se pregunta antes', (tester) async {
    await open(tester);
    await tap(tester, find.text('Depilación láser'));
    final back = find.widgetWithText(TextButton, 'Textos base');

    await tester.enterText(field('Texto'), 'Otro texto.');
    await tester.pump();
    await tap(tester, back);
    expect(find.text('Hay cambios sin publicar ni guardar.'), findsOneWidget);

    await tap(tester, find.text('Seguir editando'));
    expect(find.text('Otro texto.'), findsWidgets);

    await tap(tester, back);
    await tap(tester, find.text('Salir sin guardar'));
    expect(find.text('CONSENTIMIENTO'), findsOneWidget);
    expect(gateway.byName('Depilación láser').content.body, _laserBody);

    // Sin cambios se sale sin preguntar.
    await tap(tester, find.text('Depilación láser'));
    await tap(tester, back);
    expect(find.text('CONSENTIMIENTO'), findsOneWidget);
  });

  testWidgets('si no se publica, se dice y lo escrito sigue ahí', (
    tester,
  ) async {
    await open(tester);
    gateway.changeFailure = const OfferingFailure(
      OfferingFailureReason.unexpected,
    );
    await tap(tester, find.text('Depilación láser'));

    await tester.enterText(field('Texto'), 'Otro texto.');
    await tester.pump();
    await tap(tester, publishButton(2));
    await tap(tester, find.widgetWithText(FilledButton, 'Publicar'));

    expect(find.text('No se ha podido publicar.'), findsOneWidget);
    expect(gateway.byName('Depilación láser').version, 1);

    // Se puede volver a escribir sin perder nada.
    await tap(tester, find.text('Cancelar'));
    expect(find.text('Otro texto.'), findsWidgets);
  });
}
