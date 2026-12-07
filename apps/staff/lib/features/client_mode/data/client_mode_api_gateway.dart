import 'dart:convert';
import 'dart:typed_data';

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../domain/model/client_mode_failure.dart';
import '../domain/model/client_question.dart';
import '../domain/model/client_step.dart';
import '../domain/model/client_visit.dart';
import '../domain/model/consent_document.dart';
import '../domain/model/guardian.dart';
import '../domain/model/treatment_questions.dart';
import '../domain/port/client_mode_gateway.dart';

/// El modo clienta contra la API de la app.
///
/// Lo que queda por hacer sale de tres consultas: los pasos pendientes de la cita, los
/// textos que el centro tiene publicados para lo que la clienta acepta o rechaza, y el
/// cuestionario y los consentimientos ya rellenos con sus datos.
///
/// La firma única del final no existe en la API: se envía la misma con cada documento.
class ClientModeApiGateway implements ClientModeGateway {
  const ClientModeApiGateway(this._client);

  // Códigos de error del back (tabla de app-api.yaml) que el modo clienta distingue: el
  // paso ya no está pendiente en la cita, a la ficha le faltan datos para firmar, y el
  // centro suspendido. «No corresponde en esta cita» (`ERR-CLN-4221`) no es «ya estaba
  // guardado»: es un fallo, y se enseña.
  static const _reasons = {
    'ERR-APT-4234': ClientModeFailureReason.alreadyResolved,
    'ERR-CLN-409': ClientModeFailureReason.alreadyResolved,
    'ERR-CLN-4232': ClientModeFailureReason.alreadyResolved,
    'ERR-CLN-4231': ClientModeFailureReason.recordIncomplete,
    'ERR-CTR-4031': ClientModeFailureReason.centerSuspended,
  };

  final ApiClient _client;

  static const _optional = {
    OptionalPermission.marketing: dto.AuthorizationType.MARKETING,
    OptionalPermission.publicity: dto.AuthorizationType.PHOTO_PUBLICITY,
  };

  @override
  Future<ClientVisit> load({
    required String appointmentId,
    required String clientId,
  }) => _guarded(() async {
    final results = await Future.wait<Object>([
      _client.send(
        (api) => api.getAppFlowApi().getAppointmentFlow(id: appointmentId),
      ),
      _client.send(
        (api) => api.getAppClinicalApi().getClientMode(id: appointmentId),
      ),
      _client.send(
        (api) => api.getAppClientsApi().listClientAuthorizations(id: clientId),
      ),
    ], eagerError: true);
    final flow = results[0] as dto.AppointmentFlowResponse;
    final mode = results[1] as dto.ClientModeResponse;
    final authorizations = results[2] as List<dto.ClientAuthorizationResponse>;

    final pending = {
      for (final step in flow.steps)
        if (step.status == dto.FlowStepStatus.PENDING) step.type,
    };
    String? published(dto.AuthorizationType type) => authorizations
        .where((authorization) => authorization.type == type)
        .firstOrNull
        ?.text;
    // Sin texto publicado no hay política que presentarle: ese paso se queda pendiente.
    final privacy = pending.contains(dto.FlowStepType.PRIVACY_POLICY)
        ? published(dto.AuthorizationType.PRIVACY_POLICY)
        : null;
    final asksPhotos = pending.contains(dto.FlowStepType.PHOTO_AUTHORIZATION);
    // Lo opcional no tiene paso en la cita: se le pregunta si nunca lo ha respondido.
    String? unanswered(dto.AuthorizationType type) => authorizations
        .where(
          (authorization) =>
              authorization.type == type && authorization.pending,
        )
        .firstOrNull
        ?.text;
    final marketing = unanswered(dto.AuthorizationType.MARKETING);
    final publicity = unanswered(dto.AuthorizationType.PHOTO_PUBLICITY);
    final questionnaire = mode.questionnaire;

    return ClientVisit(
      clientName: mode.clientName,
      minor: mode.minor,
      permissions:
          privacy == null &&
              !asksPhotos &&
              marketing == null &&
              publicity == null
          ? null
          : PermissionsStep(
              privacyText: privacy,
              asksPhotos: asksPhotos,
              photosText: published(dto.AuthorizationType.CLINICAL_PHOTOS),
              marketingText: marketing,
              publicityText: publicity,
            ),
      questionnaire: questionnaire == null
          ? null
          : QuestionnaireStep(
              confirmable: questionnaire.mode == dto.QuestionnaireMode.CONFIRM,
              introduction: questionnaire.introduction,
              questions: questionnaire.questions.map(_question).toList(),
              previousAnswers: questionnaire.previousAnswers,
              treatments: [
                for (final treatment in questionnaire.treatments)
                  TreatmentQuestions(
                    lineId: treatment.lineId,
                    serviceName: treatment.serviceName,
                    questions: treatment.questions.map(_question).toList(),
                  ),
              ],
            ),
      consents: [
        for (final consent in mode.consents)
          ConsentDocument(
            lineId: consent.lineId,
            serviceName: consent.serviceName,
            title: consent.title,
            text: consent.text,
          ),
      ],
    );
  });

  @override
  Future<void> answerPrivacy(
    String appointmentId, {
    required bool accepted,
    Guardian? guardian,
  }) => _authorize(
    appointmentId,
    dto.AuthorizationType.PRIVACY_POLICY,
    accepted,
    guardian,
  );

  @override
  Future<void> answerPhotos(
    String appointmentId, {
    required bool accepted,
    Guardian? guardian,
  }) => _authorize(
    appointmentId,
    dto.AuthorizationType.CLINICAL_PHOTOS,
    accepted,
    guardian,
  );

  @override
  Future<void> answerOptional(
    String appointmentId,
    OptionalPermission permission, {
    required bool accepted,
    Guardian? guardian,
  }) => _authorize(appointmentId, _optional[permission]!, accepted, guardian);

  @override
  Future<void> confirmQuestionnaire(
    String appointmentId, {
    required Map<String, Map<String, String>> treatments,
  }) => _guarded(() async {
    await _client.send(
      (api) => api.getAppClinicalApi().submitHealthQuestionnaire(
        id: appointmentId,
        healthQuestionnaireRequest: dto.HealthQuestionnaireRequest(
          noChanges: true,
          treatments: _treatments(treatments),
        ),
      ),
    );
  });

  @override
  Future<void> submitQuestionnaire(
    String appointmentId, {
    required Map<String, String> answers,
    required Map<String, Map<String, String>> treatments,
    required Uint8List signature,
    Guardian? guardian,
    Uint8List? guardianSignature,
  }) => _guarded(() async {
    await _client.send(
      (api) => api.getAppClinicalApi().submitHealthQuestionnaire(
        id: appointmentId,
        healthQuestionnaireRequest: dto.HealthQuestionnaireRequest(
          answers: answers,
          treatments: _treatments(treatments),
          signature: base64Encode(signature),
          guardian: _guardian(guardian, guardianSignature),
        ),
      ),
    );
  });

  @override
  Future<void> signConsent(
    String appointmentId,
    String lineId, {
    required Uint8List signature,
    Guardian? guardian,
    Uint8List? guardianSignature,
  }) => _guarded(() async {
    await _client.send(
      (api) => api.getAppClinicalApi().signConsent(
        id: appointmentId,
        lineId: lineId,
        consentSignatureRequest: dto.ConsentSignatureRequest(
          signature: base64Encode(signature),
          guardian: _guardian(guardian, guardianSignature),
        ),
      ),
    );
  });

  Future<void> _authorize(
    String appointmentId,
    dto.AuthorizationType type,
    bool accepted,
    Guardian? guardian,
  ) => _guarded(() async {
    await _client.send(
      (api) => api.getAppFlowApi().recordFlowAuthorization(
        id: appointmentId,
        flowAuthorizationRequest: dto.FlowAuthorizationRequest(
          type: type,
          accepted: accepted,
          guardianName: guardian?.name,
          guardianDocument: guardian?.document,
        ),
      ),
    );
  });

  /// Quien acompaña a una menor, con su firma; `null` si la clienta es mayor de edad.
  static dto.GuardianSignature? _guardian(
    Guardian? guardian,
    Uint8List? signature,
  ) => guardian == null
      ? null
      : dto.GuardianSignature(
          name: guardian.name,
          document: guardian.document,
          signature: signature == null ? null : base64Encode(signature),
        );
  static List<dto.TreatmentAnswers> _treatments(
    Map<String, Map<String, String>> treatments,
  ) => [
    for (final MapEntry(key: lineId, value: answers) in treatments.entries)
      dto.TreatmentAnswers(lineId: lineId, answers: answers),
  ];

  static ClientQuestion _question(dto.TemplateQuestion question) =>
      ClientQuestion(
        id: question.id,
        text: question.text,
        kind: switch (question.type) {
          dto.QuestionType.YES_NO => QuestionKind.yesNo,
          dto.QuestionType.CHOICE => QuestionKind.choice,
          dto.QuestionType.TEXT => QuestionKind.text,
        },
        options: question.options ?? const [],
        mandatory: question.required_ ?? false,
      );

  Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const ClientModeFailure(ClientModeFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw ClientModeFailure(
        _reasons[rejection.code] ?? ClientModeFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const ClientModeFailure(ClientModeFailureReason.unexpected);
    }
  }
}
