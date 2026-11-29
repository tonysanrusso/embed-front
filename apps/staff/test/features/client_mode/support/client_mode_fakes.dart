import 'dart:typed_data';

import 'package:embed_staff/features/client_mode/domain/model/client_mode_failure.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_question.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_step.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_visit.dart';
import 'package:embed_staff/features/client_mode/domain/model/consent_document.dart';
import 'package:embed_staff/features/client_mode/domain/model/guardian.dart';
import 'package:embed_staff/features/client_mode/domain/model/treatment_questions.dart';
import 'package:embed_staff/features/client_mode/domain/port/client_mode_gateway.dart';

const privacyText =
    'Estética Lumière guarda tus datos para darte cita y atenderte.';

/// Le falta responder a las dos cosas: la privacidad y las fotos.
const permissionsStep = PermissionsStep(
  privacyText: privacyText,
  asksPhotos: true,
);

/// Lo opcional que el centro ofrece y ella nunca ha respondido.
const marketingText = 'Te escribimos con novedades del centro.';
const publicityText = 'Publicamos tu imagen en nuestras redes.';

/// El cuestionario de Camila, que ya lo rellenó en una visita anterior, con las preguntas
/// del láser de hoy.
const questionnaireStep = QuestionnaireStep(
  confirmable: true,
  questions: [
    ClientQuestion(
      id: 'pregnancy',
      text: '¿Estás embarazada?',
      kind: QuestionKind.yesNo,
      mandatory: true,
    ),
    ClientQuestion(
      id: 'skin',
      text: '¿Cómo es tu piel?',
      kind: QuestionKind.choice,
      options: ['Normal', 'Seca', 'Grasa', 'Mixta'],
      mandatory: false,
    ),
    ClientQuestion(
      id: 'medication',
      text: '¿Tomas alguna medicación?',
      kind: QuestionKind.text,
      mandatory: false,
    ),
  ],
  previousAnswers: {
    'pregnancy': 'NO',
    'skin': 'Seca',
    'medication': 'Ibuprofeno, a veces',
    // Una pregunta que el centro ya quitó: no se arrastra.
    'smoker': 'NO',
  },
  treatments: [
    TreatmentQuestions(
      lineId: 'linea-laser',
      serviceName: 'Láser · Piernas',
      questions: [
        ClientQuestion(
          id: 'sun',
          text: '¿Has tomado el sol en los últimos 15 días?',
          kind: QuestionKind.yesNo,
          mandatory: true,
        ),
        ClientQuestion(
          id: 'wax',
          text: '¿Te has depilado con cera este mes?',
          kind: QuestionKind.yesNo,
          mandatory: false,
        ),
      ],
    ),
  ],
);

const laserConsent = ConsentDocument(
  lineId: 'linea-laser',
  serviceName: 'Láser · Piernas',
  title: 'Consentimiento informado',
  text: 'Yo, Camila Paredes Ríos, declaro que Marta Díaz me ha explicado el tratamiento.',
);

/// La otra zona de láser de la misma cita: el mismo documento, relleno con su servicio.
const armpitsConsent = ConsentDocument(
  lineId: 'linea-axilas',
  serviceName: 'Láser · Axilas',
  title: 'Consentimiento informado',
  text: 'Yo, Camila Paredes Ríos, declaro que Marta Díaz me ha explicado el láser de axilas.',
);

/// Un servidor de mentira para el modo clienta: Camila ha llegado a su cita de láser y le
/// falta todo.
class FakeClientModeGateway implements ClientModeGateway {
  static const appointmentId = 'cita-camila';
  static const clientId = 'camila';

  ClientVisit visit = const ClientVisit(
    clientName: 'Camila Paredes Ríos',
    minor: false,
    permissions: permissionsStep,
    questionnaire: questionnaireStep,
    consents: [laserConsent],
  );

  /// Lo que falla la siguiente carga, si se pone.
  ClientModeFailure? loadFailure;

  /// Lo que falla lo siguiente que se guarde, si se pone.
  ClientModeFailure? saveFailure;

  /// Lo que falla al guardar eso en concreto («photos», «consent:linea-axilas»…), si se
  /// pone. Falla una vez.
  final failuresOn = <String, ClientModeFailure>{};

  /// Lo que se ha guardado, en orden.
  final saved = <String>[];

  /// Las respuestas al cuestionario entero, si se entregó.
  Map<String, String>? answers;

  /// Las respuestas a las preguntas de los tratamientos, por servicio.
  Map<String, Map<String, String>>? treatments;

  /// La última firma recibida, y todas, en orden.
  Uint8List? signature;
  final signatures = <Uint8List>[];

  /// Quien acompañaba a la clienta en cada cosa guardada; `null` si no iba nadie.
  final guardians = <Guardian?>[];

  /// La última firma recibida de quien la acompaña.
  Uint8List? guardianSignature;

  @override
  Future<ClientVisit> load({
    required String appointmentId,
    required String clientId,
  }) async {
    final failure = loadFailure;
    if (failure != null) {
      loadFailure = null;
      throw failure;
    }
    return visit;
  }

  @override
  Future<void> answerPrivacy(
    String appointmentId, {
    required bool accepted,
    Guardian? guardian,
  }) async {
    _failIfAsked('privacy');
    guardians.add(guardian);
    saved.add('privacy:$accepted');
  }

  @override
  Future<void> answerPhotos(
    String appointmentId, {
    required bool accepted,
    Guardian? guardian,
  }) async {
    _failIfAsked('photos');
    guardians.add(guardian);
    saved.add('photos:$accepted');
  }

  @override
  Future<void> answerOptional(
    String appointmentId,
    OptionalPermission permission, {
    required bool accepted,
    Guardian? guardian,
  }) async {
    _failIfAsked(permission.name);
    guardians.add(guardian);
    saved.add('${permission.name}:$accepted');
  }

  @override
  Future<void> confirmQuestionnaire(
    String appointmentId, {
    required Map<String, Map<String, String>> treatments,
  }) async {
    _failIfAsked('confirm');
    this.treatments = treatments;
    saved.add('confirm');
  }

  @override
  Future<void> submitQuestionnaire(
    String appointmentId, {
    required Map<String, String> answers,
    required Map<String, Map<String, String>> treatments,
    required Uint8List signature,
    Guardian? guardian,
    Uint8List? guardianSignature,
  }) async {
    _failIfAsked('submit');
    guardians.add(guardian);
    this.guardianSignature = guardianSignature;
    this.answers = answers;
    this.treatments = treatments;
    this.signature = signature;
    signatures.add(signature);
    saved.add('submit');
  }

  @override
  Future<void> signConsent(
    String appointmentId,
    String lineId, {
    required Uint8List signature,
    Guardian? guardian,
    Uint8List? guardianSignature,
  }) async {
    _failIfAsked('consent:$lineId');
    guardians.add(guardian);
    this.guardianSignature = guardianSignature;
    this.signature = signature;
    signatures.add(signature);
    saved.add('consent:$lineId');
  }

  void _failIfAsked(String what) {
    final failure = failuresOn.remove(what) ?? saveFailure;
    if (failure != null) {
      saveFailure = null;
      throw failure;
    }
  }
}
