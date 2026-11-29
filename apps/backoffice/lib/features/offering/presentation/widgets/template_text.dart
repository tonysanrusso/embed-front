import 'package:embed_shared/templates/template_content.dart';
import 'package:embed_shared/ui/templates/template_words.dart';
import 'package:embed_shared/ui/widgets/list_editor_parts.dart';

import '../../../../l10n/app_localizations.dart';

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
/// palabras del panel.
TemplateWords templateWords(AppLocalizations l10n) => TemplateWords(
  list: ListEditorWords(
    moveUp: l10n.offeredUp,
    moveDown: l10n.offeredDown,
    change: l10n.questionChange,
    remove: l10n.questionRemove,
    done: l10n.questionDone,
    addOption: l10n.questionAddOption,
    option: l10n.questionOption,
  ),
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
