import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;
import 'package:embed_shared/templates/template_content.dart';

import '../../../core/api/panel_client.dart';
import '../domain/model/base_text.dart';
import '../domain/port/base_texts_gateway.dart';
import 'offering_api_support.dart';

/// Los textos base, contra la API del panel.
class BaseTextsApiGateway implements BaseTextsGateway {
  const BaseTextsApiGateway(this._client);

  final PanelClient _client;

  static const _kinds = {
    dto.BaseTemplateType.PRIVACY_POLICY: TemplateKind.privacyPolicy,
    dto.BaseTemplateType.PHOTO_AUTHORIZATION: TemplateKind.photoAuthorization,
    dto.BaseTemplateType.MARKETING_CONSENT: TemplateKind.marketingConsent,
    dto.BaseTemplateType.PHOTO_PUBLICITY: TemplateKind.photoPublicity,
    dto.BaseTemplateType.CONSENT: TemplateKind.consent,
    dto.BaseTemplateType.HEALTH_QUESTIONNAIRE: TemplateKind.healthQuestionnaire,
    dto.BaseTemplateType.TREATMENT_QUESTIONS: TemplateKind.treatmentQuestions,
  };

  static const _answers = {
    dto.BaseTemplateQuestionTypeEnum.YES_NO: AnswerKind.yesNo,
    dto.BaseTemplateQuestionTypeEnum.CHOICE: AnswerKind.choice,
    dto.BaseTemplateQuestionTypeEnum.TEXT: AnswerKind.text,
  };

  static dto.BaseTemplateType _kindDto(TemplateKind kind) =>
      _kinds.entries.firstWhere((entry) => entry.value == kind).key;

  static dto.BaseTemplateContent _contentDto(TemplateContent content) =>
      dto.BaseTemplateContent(
        body: content.body.isEmpty ? null : content.body,
        questions: [
          for (final question in content.questions)
            dto.BaseTemplateQuestion(
              id: question.id,
              text: question.text,
              type: _answers.entries
                  .firstWhere((entry) => entry.value == question.kind)
                  .key,
              options: question.options,
              alertOn: question.alertOn,
              required_: question.required,
            ),
        ],
      );

  @override
  Future<List<BaseText>> list(String countryCode) => guardOffering(() async {
    final templates = await _client.send(
      (api) => api.getBackofficeContentApi().listBaseTemplates(
        countryCode: countryCode,
      ),
    );
    return [
      for (final template in templates)
        BaseText(
          id: template.id,
          kind: _kinds[template.type]!,
          name: template.name,
          active: template.active,
          version: template.versionNumber,
          publishedOn: template.publishedAt.toLocal(),
          content: TemplateContent(
            body: template.content.body ?? '',
            questions: [
              for (final question
                  in template.content.questions ??
                      const <dto.BaseTemplateQuestion>[])
                TemplateQuestion(
                  id: question.id,
                  text: question.text,
                  kind: _answers[question.type]!,
                  options: question.options ?? const [],
                  alertOn: question.alertOn ?? const [],
                  required: question.required_ ?? false,
                ),
            ],
          ),
        ),
    ];
  });

  @override
  Future<void> create(
    String countryCode,
    TemplateKind kind,
    String name,
    TemplateContent content,
  ) => guardOffering(
    () => _client.send(
      (api) => api.getBackofficeContentApi().createBaseTemplate(
        baseTemplateCreateRequest: dto.BaseTemplateCreateRequest(
          countryCode: countryCode,
          type: _kindDto(kind),
          name: name.trim(),
          content: _contentDto(content),
        ),
      ),
    ),
  );

  @override
  Future<void> publish(String id, TemplateContent content) => guardOffering(
    () => _client.send(
      (api) => api.getBackofficeContentApi().publishBaseTemplateVersion(
        id: id,
        baseTemplateVersionRequest: dto.BaseTemplateVersionRequest(
          content: _contentDto(content),
        ),
      ),
    ),
  );

  @override
  Future<void> update(
    String id, {
    required String name,
    required bool active,
  }) => guardOffering(
    () => _client.send(
      (api) => api.getBackofficeContentApi().updateBaseTemplate(
        id: id,
        baseTemplateUpdateRequest: dto.BaseTemplateUpdateRequest(
          name: name.trim(),
          active: active,
        ),
      ),
    ),
  );
}
