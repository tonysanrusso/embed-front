import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../../../core/api/branch_directory.dart';
import '../domain/model/center_templates.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/documents_gateway.dart';
import 'settings_guard.dart';

/// Los documentos del centro, contra la API de la app.
class DocumentsApiGateway implements DocumentsGateway {
  const DocumentsApiGateway(this._client, this._branches);

  final ApiClient _client;
  final BranchDirectory _branches;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-CAT-409': SettingsFailureReason.templateNameTaken,
    'ERR-CAT-4224': SettingsFailureReason.invalid,
    'ERR-CAT-4227': SettingsFailureReason.templateInUse,
    'ERR-CAT-4092': SettingsFailureReason.templatePublished,
  };

  static const _kinds = {
    dto.TemplateType.PRIVACY_POLICY: TemplateKind.privacyPolicy,
    dto.TemplateType.PHOTO_AUTHORIZATION: TemplateKind.photoAuthorization,
    dto.TemplateType.MARKETING_CONSENT: TemplateKind.marketingConsent,
    dto.TemplateType.PHOTO_PUBLICITY: TemplateKind.photoPublicity,
    dto.TemplateType.CONSENT: TemplateKind.consent,
    dto.TemplateType.HEALTH_QUESTIONNAIRE: TemplateKind.healthQuestionnaire,
    dto.TemplateType.TREATMENT_QUESTIONS: TemplateKind.treatmentQuestions,
  };

  static const _answers = {
    dto.QuestionType.YES_NO: AnswerKind.yesNo,
    dto.QuestionType.CHOICE: AnswerKind.choice,
    dto.QuestionType.TEXT: AnswerKind.text,
  };

  static TemplateContent _content(dto.TemplateContent content) =>
      TemplateContent(
        body: content.body ?? '',
        questions: [
          for (final question in content.questions ?? const [])
            TemplateQuestion(
              id: question.id,
              text: question.text,
              kind: _answers[question.type]!,
              options: question.options ?? const [],
              alertOn: question.alertOn ?? const [],
              required: question.required_ ?? false,
            ),
        ],
      );

  /// Como lo espera el servidor: un cuestionario lleva preguntas y, si acaso, una
  /// introducción; lo demás, solo texto.
  static dto.TemplateContent _toDto(TemplateContent content) {
    final body = content.body.trim();
    return dto.TemplateContent(
      body: body.isEmpty ? null : body,
      questions: content.questions.isEmpty
          ? null
          : [
              for (final question in content.questions.map((q) => q.clean))
                dto.TemplateQuestion(
                  id: question.id,
                  text: question.text,
                  type: _answers.entries
                      .firstWhere((entry) => entry.value == question.kind)
                      .key,
                  options: question.options.isEmpty ? null : question.options,
                  alertOn: question.alertOn.isEmpty ? null : question.alertOn,
                  required_: question.required,
                ),
            ],
    );
  }

  @override
  Future<CenterTemplates> templates() => guardSettings(() async {
    final branch = await _branches.main();
    final own = await _client.send(
      (api) => api.getAppTemplatesApi().listTemplates(),
    );
    final library = await _client.send(
      (api) => api.getAppTemplatesApi().listBaseTemplates(),
    );

    TemplateVersion? version(dto.TemplateVersionResponse? version) {
      if (version == null) {
        return null;
      }
      final published = version.publishedAt;
      final day = published == null ? null : branch.wallClock(published);
      return TemplateVersion(
        number: version.versionNumber,
        content: _content(version.content),
        publishedOn: day == null
            ? null
            : DateTime(day.year, day.month, day.day),
      );
    }

    return CenterTemplates(
      all: [
        for (final template in own)
          CenterTemplate(
            id: template.id,
            kind: _kinds[template.type]!,
            name: template.name,
            active: template.active,
            libraryUpdate: template.baseUpdateAvailable,
            current: version(template.current),
            draft: version(template.draft),
            consentValidityMonths: template.consentValidityMonths,
          ),
      ],
      library: [
        for (final template in library)
          LibraryText(
            id: template.id,
            kind: _kinds[template.type]!,
            name: template.name,
          ),
      ],
    );
  });

  @override
  Future<String> copy(String libraryId) => guardSettings(() async {
    final created = await _client.send(
      (api) => api.getAppTemplatesApi().createTemplate(
        templateCreateRequest: dto.TemplateCreateRequest(
          baseTemplateId: libraryId,
        ),
      ),
    );
    return created.id;
  }, reasons: _reasons);

  @override
  Future<String> create(
    TemplateKind kind,
    String name,
    TemplateContent content,
  ) => guardSettings(() async {
    final created = await _client.send(
      (api) => api.getAppTemplatesApi().createTemplate(
        templateCreateRequest: dto.TemplateCreateRequest(
          type: _kinds.entries.firstWhere((entry) => entry.value == kind).key,
          name: name,
          content: _toDto(content),
        ),
      ),
    );
    return created.id;
  }, reasons: _reasons);

  @override
  Future<void> saveDraft(String id, TemplateContent content) => guardSettings(
    () => _client.send(
      (api) => api.getAppTemplatesApi().saveTemplateDraft(
        id: id,
        templateContent: _toDto(content),
      ),
    ),
    reasons: _reasons,
  );

  @override
  Future<void> publish(String id) => guardSettings(
    () => _client.send(
      (api) => api.getAppTemplatesApi().publishTemplateDraft(
        id: id,
        templatePublicationRequest: dto.TemplatePublicationRequest(
          validated: true,
        ),
      ),
    ),
    reasons: _reasons,
  );

  @override
  Future<void> setConsentValidity(String id, int? months) => guardSettings(
    () => _client.send(
      (api) => api.getAppTemplatesApi().setConsentValidity(
        id: id,
        consentValidityRequest: dto.ConsentValidityRequest(months: months),
      ),
    ),
    reasons: _reasons,
  );

  @override
  Future<void> update(
    String id, {
    required String name,
    required bool active,
  }) => guardSettings(
    () => _client.send(
      (api) => api.getAppTemplatesApi().updateTemplate(
        id: id,
        templateUpdateRequest: dto.TemplateUpdateRequest(
          name: name,
          active: active,
        ),
      ),
    ),
    reasons: _reasons,
  );

  @override
  Future<void> discard(String id) => guardSettings(
    () =>
        _client.send((api) => api.getAppTemplatesApi().discardTemplate(id: id)),
    reasons: _reasons,
  );

  @override
  Future<void> discardDraft(String id) => guardSettings(
    () => _client.send(
      (api) => api.getAppTemplatesApi().discardTemplateDraft(id: id),
    ),
    reasons: _reasons,
  );

  @override
  Future<TemplateContent> adoptLibraryUpdate(String id) => guardSettings(
    () async {
      final adopted = await _client.send(
        (api) => api.getAppTemplatesApi().adoptBaseTemplateUpdate(id: id),
      );
      final draft = adopted.draft;
      return draft == null ? const TemplateContent() : _content(draft.content);
    },
    reasons: _reasons,
  );
}
