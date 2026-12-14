import 'package:intl/intl.dart';

import 'package:embed_shared/ui/templates/template_words.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/center_templates.dart';
import 'list_editor_words.dart';

/// Cómo se llama una clase de documento.
String templateKindName(AppLocalizations l10n, TemplateKind kind) =>
    switch (kind) {
      TemplateKind.privacyPolicy => l10n.templatePrivacyPolicy,
      TemplateKind.photoAuthorization => l10n.templatePhotoAuthorization,
      TemplateKind.marketingConsent => l10n.templateMarketingConsent,
      TemplateKind.photoPublicity => l10n.templatePhotoPublicity,
      TemplateKind.consent => l10n.templateConsent,
      TemplateKind.healthQuestionnaire => l10n.templateHealthQuestionnaire,
      TemplateKind.treatmentQuestions => l10n.templateTreatmentQuestions,
    };

/// Los textos con los que se editan y se leen los documentos y sus preguntas, con las
/// palabras de la app.
TemplateWords templateWords(AppLocalizations l10n) => TemplateWords(
  list: listEditorWords(l10n),
  fieldName: (field) => switch (field) {
    TemplateField.clientName => l10n.templateFieldClientName,
    TemplateField.clientDocument => l10n.templateFieldClientDocument,
    TemplateField.serviceName => l10n.templateFieldServiceName,
    TemplateField.date => l10n.templateFieldDate,
    TemplateField.professionalName => l10n.templateFieldProfessionalName,
    TemplateField.professionalLicense => l10n.templateFieldProfessionalLicense,
    TemplateField.centerName => l10n.templateFieldCenterName,
  },
  answerKindName: (kind) => switch (kind) {
    AnswerKind.yesNo => l10n.answerYesNo,
    AnswerKind.choice => l10n.answerChoice,
    AnswerKind.text => l10n.answerText,
  },
  yes: l10n.answerYes,
  no: l10n.answerNo,
  choiceOf: l10n.answerChoiceOf,
  requiredShort: l10n.questionRequiredShort,
  alertSummary: l10n.questionAlertSummary,
  flawText: l10n.questionFlawText,
  flawOptions: l10n.questionFlawOptions,
  questionLabel: l10n.questionLabel,
  questionRequired: l10n.questionRequired,
  alertHint: l10n.questionAlertHint,
  addQuestion: l10n.questionAdd,
  unwritten: l10n.questionUnwritten,
  bodyLabel: l10n.documentBody,
  introLabel: l10n.documentIntro,
  fieldsHint: l10n.documentFieldsHint,
);

String _day(String locale, DateTime day) =>
    DateFormat.yMMMd(locale).format(day);

/// En qué está un documento, para su etiqueta, y lo que conviene saber de ello al lado.
typedef DocumentState = ({String label, StatusTone tone, String? detail});

/// En qué está un documento: «En uso · versión 2», y aparte «Publicada el 12 nov 2026».
DocumentState templateState(
  AppLocalizations l10n,
  String locale,
  CenterTemplate template,
) {
  final current = template.current;
  if (!template.active) {
    return (
      label: l10n.documentsRetired,
      tone: StatusTone.inactive,
      detail: null,
    );
  }
  if (current == null) {
    return (
      label: l10n.statusUnpublished,
      tone: StatusTone.attention,
      detail: template.kind.single
          ? l10n.documentsUnpublishedSingle
          : l10n.documentsUnpublishedConsent,
    );
  }
  final published = current.publishedOn;
  return (
    label: l10n.documentsInUseVersion(current.number),
    tone: StatusTone.positive,
    detail: published == null
        ? null
        : l10n.documentsPublishedOn(_day(locale, published)),
  );
}

/// Cada cuánto se firma un consentimiento, en pocas palabras: «En cada cita» o «Vale 12
/// meses».
String consentValidityText(AppLocalizations l10n, CenterTemplate template) =>
    switch (template.consentValidityMonths) {
      null => l10n.consentEveryVisit,
      final months => l10n.consentLastsMonths(months),
    };

/// La versión en uso, con su número y su día: «Versión 2, publicada el 12 nov 2026.»
String templateVersionLine(
  AppLocalizations l10n,
  String locale,
  TemplateVersion current,
) {
  final published = current.publishedOn;
  return published == null
      ? l10n.documentCurrentVersion(current.number)
      : l10n.documentCurrentHint(current.number, _day(locale, published));
}
