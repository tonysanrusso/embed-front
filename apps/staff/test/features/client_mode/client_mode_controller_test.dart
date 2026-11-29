import 'dart:typed_data';

import 'package:embed_staff/features/client_mode/application/client_mode_controller.dart';
import 'package:embed_staff/features/client_mode/application/client_mode_ports.dart';
import 'package:embed_staff/features/client_mode/application/client_mode_state.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_mode_failure.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_step.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_visit.dart';
import 'package:embed_staff/features/client_mode/domain/model/consent_document.dart';
import 'package:embed_staff/features/client_mode/domain/model/guardian.dart';
import 'package:embed_staff/features/client_mode/domain/model/questionnaire_answers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embed_shared/api/no_retry.dart';

import 'support/client_mode_fakes.dart';

/// La lógica del modo clienta, con un servidor de mentira.
void main() {
  const key = (
    appointmentId: FakeClientModeGateway.appointmentId,
    clientId: FakeClientModeGateway.clientId,
  );
  final signature = Uint8List.fromList([1, 2, 3]);
  const unreachable = ClientModeFailure(ClientModeFailureReason.unreachable);
  const answers = QuestionnaireAnswers(
    general: {'pregnancy': 'NO', 'skin': 'Mixta'},
    treatments: {
      'linea-laser': {'sun': 'NO'},
    },
  );

  late FakeClientModeGateway gateway;
  late ProviderContainer container;

  setUp(() {
    gateway = FakeClientModeGateway();
    container = ProviderContainer(
      retry: noRetry,
      overrides: [clientModeGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<ClientModeController> open() async {
    container.listen(clientModeControllerProvider(key), (_, _) {});
    final controller = container.read(
      clientModeControllerProvider(key).notifier,
    );
    await settle();
    return controller;
  }

  ClientModeState state() => container.read(clientModeControllerProvider(key));

  test('son tres pantallas: sus datos, el cuestionario y una firma', () async {
    final controller = await open();
    expect(state().steps, hasLength(3));
    expect(state().step, isA<PermissionsStep>());

    await controller.answerPermissions(privacy: true, photos: false);
    expect(gateway.saved, ['privacy:true', 'photos:false']);
    expect(state().step, isA<QuestionnaireStep>());

    // Tiene un cuestionario vigente: lo confirma sin firmar, y se guarda ya.
    await controller.confirmQuestionnaire({
      'linea-laser': {'sun': 'NO'},
    });
    expect(gateway.saved.last, 'confirm');
    final sign = state().step;
    expect(sign, isA<SignStep>());
    expect((sign! as SignStep).questionnaire, isFalse);

    await controller.sign(signature);

    expect(gateway.saved, [
      'privacy:true',
      'photos:false',
      'confirm',
      'consent:linea-laser',
    ]);
    expect(gateway.treatments, {
      'linea-laser': {'sun': 'NO'},
    });
    expect(gateway.signature, signature);
    expect(state().step, isNull);
    expect(state().ended, isFalse);
  });

  test(
    'el cuestionario relleno espera a la firma, que vale para todo',
    () async {
      gateway.visit = const ClientVisit(
        clientName: 'Camila Paredes Ríos',
        minor: false,
        questionnaire: questionnaireStep,
        consents: [laserConsent, armpitsConsent],
      );
      final controller = await open();
      expect(state().steps, hasLength(2));

      // Algo ha cambiado: lo rellena de nuevo, y entonces también lo firma.
      controller.refillQuestionnaire();
      expect(state().refilling, isTrue);
      controller.keepAnswers(answers);
      expect(gateway.saved, isEmpty);
      final sign = state().step! as SignStep;
      expect(sign.questionnaire, isTrue);
      expect(sign.consents, hasLength(2));

      await controller.sign(signature);

      expect(gateway.saved, [
        'submit',
        'consent:linea-laser',
        'consent:linea-axilas',
      ]);
      expect(gateway.answers, answers.general);
      expect(gateway.treatments, answers.treatments);
      // La misma firma con cada documento.
      expect(gateway.signatures, [signature, signature, signature]);
      expect(state().step, isNull);
    },
  );

  test('antes de firmar puede volver a cambiar una respuesta', () async {
    gateway.visit = const ClientVisit(
      clientName: 'Camila Paredes Ríos',
      minor: false,
      questionnaire: questionnaireStep,
    );
    final controller = await open();
    // Con un cuestionario vigente y nada más, no hay nada que firmar.
    expect(state().steps, hasLength(1));

    controller.refillQuestionnaire();
    expect(state().steps, hasLength(2));
    controller.keepAnswers(answers);
    expect(state().step, isA<SignStep>());

    controller.reviseAnswers();
    expect(state().step, isA<QuestionnaireStep>());
    expect(state().answers, answers);
    expect(gateway.saved, isEmpty);
  });

  test(
    'si no acepta la privacidad, queda apuntado y devuelve la tablet',
    () async {
      final controller = await open();

      await controller.answerPermissions(privacy: false, photos: true);

      // Lo de las fotos, entonces, no se guarda.
      expect(gateway.saved, ['privacy:false']);
      expect(state().step, isNull);
      expect(state().ended, isTrue);
    },
  );

  test(
    'si no se puede guardar, sigue en la misma pantalla y puede reintentar',
    () async {
      final controller = await open();
      gateway.saveFailure = unreachable;

      await controller.answerPermissions(privacy: true, photos: true);
      expect(state().step, isA<PermissionsStep>());
      expect(state().failure?.reason, ClientModeFailureReason.unreachable);
      expect(state().busy, isFalse);
      expect(state().saved, isEmpty);

      await controller.answerPermissions(privacy: true, photos: true);
      expect(state().step, isA<QuestionnaireStep>());
      expect(state().failure, isNull);
    },
  );

  test(
    'lo opcional se guarda después de lo demás, cada respuesta por su lado',
    () async {
      gateway.visit = const ClientVisit(
        clientName: 'Camila Paredes Ríos',
        minor: false,
        permissions: PermissionsStep(
          privacyText: privacyText,
          asksPhotos: true,
          marketingText: marketingText,
          publicityText: publicityText,
        ),
      );
      final controller = await open();
      gateway.failuresOn['publicity'] = unreachable;

      await controller.answerPermissions(
        privacy: true,
        photos: false,
        optional: {
          OptionalPermission.marketing: false,
          OptionalPermission.publicity: true,
        },
      );
      // Decir que no también es una respuesta: queda guardada y no se le vuelve a preguntar.
      expect(gateway.saved, [
        'privacy:true',
        'photos:false',
        'marketing:false',
      ]);
      expect(state().step, isA<PermissionsStep>());
      expect(state().saved, {
        SavedPart.privacy,
        SavedPart.photos,
        SavedPart.marketing,
      });

      // Al reintentar solo entra lo que faltaba.
      await controller.answerPermissions(
        privacy: true,
        photos: false,
        optional: {
          OptionalPermission.marketing: false,
          OptionalPermission.publicity: true,
        },
      );
      expect(gateway.saved.last, 'publicity:true');
      expect(gateway.saved, hasLength(4));
      expect(state().ended, isFalse);
    },
  );

  test('sin aceptar la privacidad, lo opcional tampoco se guarda', () async {
    gateway.visit = const ClientVisit(
      clientName: 'Camila Paredes Ríos',
      minor: false,
      permissions: PermissionsStep(
        privacyText: privacyText,
        marketingText: marketingText,
        publicityText: publicityText,
      ),
    );
    final controller = await open();

    await controller.answerPermissions(
      privacy: false,
      optional: {OptionalPermission.marketing: true},
    );

    expect(gateway.saved, ['privacy:false']);
    expect(state().ended, isTrue);
  });

  test('lo opcional de una menor lo responde con quien la acompaña', () async {
    gateway.visit = const ClientVisit(
      clientName: 'Camila Paredes Ríos',
      minor: true,
      permissions: PermissionsStep(
        marketingText: marketingText,
        publicityText: publicityText,
      ),
    );
    final controller = await open();
    const rosa = Guardian(name: 'Rosa Paredes', document: 'DNI 40112233');
    controller.identifyGuardian(rosa);

    await controller.answerPermissions(
      optional: {
        OptionalPermission.marketing: false,
        OptionalPermission.publicity: false,
      },
    );

    expect(gateway.saved, ['marketing:false', 'publicity:false']);
    expect(gateway.guardians, [rosa, rosa]);
  });

  test('lo que ya entró no se repite al reintentar', () async {
    final controller = await open();
    gateway.failuresOn['photos'] = unreachable;

    await controller.answerPermissions(privacy: true, photos: true);
    expect(gateway.saved, ['privacy:true']);
    expect(state().step, isA<PermissionsStep>());
    expect(state().saved, {SavedPart.privacy});

    await controller.answerPermissions(privacy: true, photos: true);
    expect(gateway.saved, ['privacy:true', 'photos:true']);
    expect(state().step, isA<QuestionnaireStep>());
  });

  test('si una firma no entra, las demás no se repiten y el cuestionario ya no se cambia', () async {
    gateway.visit = ClientVisit(
      clientName: 'Camila Paredes Ríos',
      minor: false,
      questionnaire: QuestionnaireStep(
        confirmable: false,
        questions: questionnaireStep.questions,
        previousAnswers: const {},
        treatments: questionnaireStep.treatments,
      ),
      consents: const [laserConsent, armpitsConsent],
    );
    final controller = await open();
    controller.keepAnswers(answers);
    gateway.failuresOn['consent:linea-axilas'] = unreachable;

    await controller.sign(signature);
    expect(gateway.saved, ['submit', 'consent:linea-laser']);
    expect(state().step, isA<SignStep>());
    expect(state().failure?.reason, ClientModeFailureReason.unreachable);
    expect(state().signedConsents, {'linea-laser'});

    // El cuestionario ya está guardado con su firma: no se vuelve a él.
    controller.reviseAnswers();
    expect(state().step, isA<SignStep>());

    await controller.sign(signature);
    expect(gateway.saved, [
      'submit',
      'consent:linea-laser',
      'consent:linea-axilas',
    ]);
    expect(state().step, isNull);
  });

  test('lo que ya estaba resuelto se da por hecho y sigue', () async {
    final controller = await open();
    gateway.saveFailure = const ClientModeFailure(
      ClientModeFailureReason.alreadyResolved,
    );

    await controller.answerPermissions(privacy: true, photos: true);

    expect(gateway.saved, ['photos:true']);
    expect(state().step, isA<QuestionnaireStep>());
    expect(state().failure, isNull);
  });

  test('si no se puede cargar lo dice y deja reintentar', () async {
    gateway.loadFailure = const ClientModeFailure(
      ClientModeFailureReason.unexpected,
    );
    final controller = await open();
    expect(state().visit, isNull);
    expect(state().failure?.reason, ClientModeFailureReason.unexpected);

    await controller.retry();

    expect(state().failure, isNull);
    expect(state().step, isA<PermissionsStep>());
  });

  test('quien acompaña a una menor se identifica y firma con ella', () async {
    gateway.visit = const ClientVisit(
      clientName: 'Camila Paredes Ríos',
      minor: true,
      permissions: PermissionsStep(asksPhotos: true),
      consents: [laserConsent],
    );
    final controller = await open();
    expect(state().step, isA<GuardianStep>());
    expect(state().steps, hasLength(3));
    expect(state().guardian, isNull);

    controller.identifyGuardian(
      const Guardian(name: 'Rosa Paredes Luna', document: 'DNI 40112233'),
    );
    expect(state().step, isA<PermissionsStep>());
    // Identificarse dos veces no salta una pantalla.
    controller.identifyGuardian(
      const Guardian(name: 'Otra persona', document: 'X'),
    );
    expect(state().step, isA<PermissionsStep>());
    expect(state().guardian?.name, 'Rosa Paredes Luna');

    await controller.answerPermissions(photos: true);
    await controller.sign(
      signature,
      guardianSignature: Uint8List.fromList([9, 9]),
    );

    expect(gateway.saved, ['photos:true', 'consent:linea-laser']);
    expect(gateway.guardians.map((guardian) => guardian?.document), [
      'DNI 40112233',
      'DNI 40112233',
    ]);
    expect(gateway.guardianSignature, [9, 9]);
    expect(state().step, isNull);
  });

  test('una menor sin nada pendiente no pide a nadie que se identifique', () {
    const visit = ClientVisit(clientName: 'Camila Paredes Ríos', minor: true);
    expect(visit.steps(), isEmpty);
  });

  test('sin nada que firmar no hay pantalla de firma', () {
    const visit = ClientVisit(
      clientName: 'Camila Paredes Ríos',
      minor: false,
      permissions: permissionsStep,
      questionnaire: questionnaireStep,
    );
    expect(visit.steps().whereType<SignStep>(), isEmpty);
    // Si decide rellenarlo de nuevo, sí: lo firma.
    expect(
      visit.steps(refilling: true).whereType<SignStep>().single.questionnaire,
      isTrue,
    );
  });

  test('dos servicios con el mismo consentimiento salen como uno', () {
    const peeling = ConsentDocument(
      lineId: 'linea-peeling',
      serviceName: 'Peeling',
      title: 'Consentimiento de peeling',
      text: 'Texto del peeling.',
    );
    final groups = ConsentGroup.of(const [
      laserConsent,
      peeling,
      armpitsConsent,
    ]);
    expect(groups.map((group) => group.title), [
      'Consentimiento informado',
      'Consentimiento de peeling',
    ]);
    expect(groups.first.documents.map((document) => document.lineId), [
      'linea-laser',
      'linea-axilas',
    ]);
  });

  test('cuenta todas las respuestas, también las de sus tratamientos', () {
    expect(answers.count, 3);
  });

  test('el cuestionario sabe cuándo está todo lo obligatorio respondido', () {
    expect(questionnaireStep.answered(const {}), isFalse);
    expect(questionnaireStep.answered(const {'pregnancy': 'NO'}), isTrue);
    expect(questionnaireStep.treatmentsAnswered(const {}), isFalse);
    // La opcional sola no basta.
    expect(
      questionnaireStep.treatmentsAnswered(const {
        'linea-laser': {'wax': 'YES'},
      }),
      isFalse,
    );
    expect(
      questionnaireStep.treatmentsAnswered(const {
        'linea-laser': {'sun': 'YES'},
      }),
      isTrue,
    );
  });
}
