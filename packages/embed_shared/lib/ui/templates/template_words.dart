import '../../templates/template_content.dart';
import '../widgets/list_editor_parts.dart';

/// Los textos con los que se editan y se leen los documentos y sus preguntas. Cada app los
/// pone con los suyos.
class TemplateWords {
  const TemplateWords({
    required this.list,
    required this.fieldName,
    required this.answerKindName,
    required this.yes,
    required this.no,
    required this.choiceOf,
    required this.requiredShort,
    required this.alertSummary,
    required this.flawText,
    required this.flawOptions,
    required this.questionLabel,
    required this.questionRequired,
    required this.alertHint,
    required this.addQuestion,
    required this.unwritten,
    required this.bodyLabel,
    required this.introLabel,
    required this.fieldsHint,
  });

  final ListEditorWords list;

  /// Cómo se le llama a un campo que se rellena solo, y a una forma de responder.
  final String Function(TemplateField field) fieldName;
  final String Function(AnswerKind kind) answerKindName;
  final String yes;
  final String no;

  /// «A elegir entre: …», con las opciones ya juntas.
  final String Function(String options) choiceOf;
  final String requiredShort;

  /// «Avisa si responde: …», con las respuestas ya juntas.
  final String Function(String answers) alertSummary;

  /// Lo que le falta a una pregunta: su texto, o sus opciones.
  final String flawText;
  final String flawOptions;

  /// El rótulo de la pregunta que hace ese número.
  final String Function(int number) questionLabel;
  final String questionRequired;
  final String alertHint;
  final String addQuestion;

  /// Lo que se enseña de una pregunta que aún no dice nada.
  final String unwritten;

  /// El rótulo del texto de un documento, y el de la introducción de un cuestionario.
  final String bodyLabel;
  final String introLabel;

  /// Lo que se dice sobre los campos que se rellenan solos.
  final String fieldsHint;

  /// Una respuesta como se lee: el sí y el no, o la opción tal cual.
  String answerName(String answer) => switch (answer) {
    TemplateQuestion.yes => yes,
    TemplateQuestion.no => no,
    _ => answer,
  };

  /// Una pregunta en una línea: «Sí o no · Obligatoria · Avisa si responde: Sí», o lo que
  /// le falta para poder guardarse.
  String questionSummary(TemplateQuestion question) => switch (question.flaw) {
    QuestionFlaw.noText => flawText,
    QuestionFlaw.options => flawOptions,
    null => [
      // De una de elegir se dice entre qué.
      question.kind == AnswerKind.choice
          ? choiceOf(question.options.join(', '))
          : answerKindName(question.kind),
      if (question.required) requiredShort,
      if (question.alertOn.isNotEmpty)
        alertSummary(question.alertOn.map(answerName).join(', ')),
    ].join(' · '),
  };
}
