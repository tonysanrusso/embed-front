// Lo que dice un documento que la clienta acepta, firma o responde: lo comparten la app
// del personal, donde cada centro escribe los suyos, y el panel de plataforma, donde se
// escriben los que se ofrecen a todos. Dart puro: es modelo, y lo importan los dominios.

/// Para qué sirve un documento que la clienta acepta, firma o responde.
enum TemplateKind {
  privacyPolicy,
  photoAuthorization,
  marketingConsent,
  photoPublicity,

  /// Lo que firma antes de un tratamiento.
  consent,

  /// El cuestionario de salud del centro, común a los servicios que lo piden.
  healthQuestionnaire,

  /// Las preguntas propias de un tratamiento, que se suman al de salud.
  treatmentQuestions;

  /// El centro tiene uno solo de esta clase; de consentimientos y de preguntas de
  /// tratamiento, los que hagan falta.
  bool get single => this != consent && this != treatmentQuestions;

  /// Lleva preguntas, no un texto que se lee y se acepta.
  bool get questionnaire =>
      this == healthQuestionnaire || this == treatmentQuestions;

  /// Se le enseña a cada clienta, sea cual sea el servicio, y dice sí o no.
  bool get forEveryClient => single && !questionnaire;

  /// Los campos que se rellenan solos en un texto de esta clase. Lo que se acepta al
  /// registrarse no sabe de servicios ni de profesionales, y un cuestionario no lleva.
  List<TemplateField> get fields => switch (this) {
    consent => TemplateField.values,
    healthQuestionnaire || treatmentQuestions => const [],
    _ => const [
      TemplateField.clientName,
      TemplateField.clientDocument,
      TemplateField.date,
      TemplateField.centerName,
    ],
  };
}

/// Un dato que el texto no escribe: se rellena al enseñárselo a la clienta.
enum TemplateField {
  clientName('client.fullName'),
  clientDocument('client.document'),
  serviceName('service.name'),
  date('date'),
  professionalName('professional.fullName'),
  professionalLicense('professional.licenseNumber'),
  centerName('center.name');

  const TemplateField(this.key);

  final String key;

  /// Como va escrito dentro del texto.
  String get token => '{{$key}}';
}

/// Cómo se responde una pregunta.
enum AnswerKind { yesNo, choice, text }

/// Lo que le falta a una pregunta para poder guardarse.
enum QuestionFlaw {
  noText,

  /// De elegir, necesita al menos dos opciones, escritas y distintas.
  options,
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// Una pregunta de un cuestionario.
class TemplateQuestion {
  const TemplateQuestion({
    required this.id,
    required this.text,
    required this.kind,
    this.options = const [],
    this.alertOn = const [],
    this.required = false,
  });

  /// Una recién añadida: de sí o no, y aún sin escribir.
  const TemplateQuestion.fresh(this.id)
    : text = '',
      kind = AnswerKind.yesNo,
      options = const [],
      alertOn = const [],
      required = false;

  /// Las dos respuestas de una pregunta de sí o no, como las guarda el centro.
  static const yes = 'YES';
  static const no = 'NO';

  /// Con él se guardan las respuestas: no cambia aunque cambie el texto, y no se enseña.
  final String id;
  final String text;
  final AnswerKind kind;

  /// Entre qué se elige; solo en una de elegir.
  final List<String> options;

  /// Las respuestas que se marcan como alerta en la ficha de la clienta.
  final List<String> alertOn;

  /// Hay que responderla para seguir.
  final bool required;

  /// Las respuestas con las que puede avisar.
  List<String> get answers => switch (kind) {
    AnswerKind.yesNo => const [yes, no],
    AnswerKind.choice => [
      for (final option in options)
        if (option.trim().isNotEmpty) option,
    ],
    AnswerKind.text => const [],
  };

  QuestionFlaw? get flaw {
    if (text.trim().isEmpty) {
      return QuestionFlaw.noText;
    }
    if (kind != AnswerKind.choice) {
      return null;
    }
    final written = [for (final option in options) option.trim()];
    return written.length < 2 ||
            written.any((option) => option.isEmpty) ||
            written.toSet().length != written.length
        ? QuestionFlaw.options
        : null;
  }

  TemplateQuestion _with({
    String? text,
    AnswerKind? kind,
    List<String>? options,
    List<String>? alertOn,
    bool? required,
  }) => TemplateQuestion(
    id: id,
    text: text ?? this.text,
    kind: kind ?? this.kind,
    options: options ?? this.options,
    alertOn: alertOn ?? this.alertOn,
    required: required ?? this.required,
  );

  TemplateQuestion withText(String text) => _with(text: text);

  TemplateQuestion withRequired({required bool required}) =>
      _with(required: required);

  /// Cambia cómo se responde. Las opciones y los avisos de antes ya no valen; una de
  /// elegir empieza con dos opciones por escribir.
  TemplateQuestion withKind(AnswerKind kind) => kind == this.kind
      ? this
      : _with(
          kind: kind,
          options: kind == AnswerKind.choice ? const ['', ''] : const [],
          alertOn: const [],
        );

  TemplateQuestion withNewOption() => _with(options: [...options, '']);

  /// Cambia el texto de una opción; si avisaba, sigue avisando con el texto nuevo.
  TemplateQuestion withOption(int index, String value) {
    final old = options[index];
    return _with(
      options: [
        for (var i = 0; i < options.length; i++)
          if (i == index) value else options[i],
      ],
      alertOn: [
        for (final answer in alertOn)
          if (answer == old) value else answer,
      ],
    );
  }

  TemplateQuestion withoutOption(int index) => _with(
    options: [
      for (var i = 0; i < options.length; i++)
        if (i != index) options[i],
    ],
    alertOn: [
      for (final answer in alertOn)
        if (answer != options[index]) answer,
    ],
  );

  /// Pone o quita el aviso con esa respuesta.
  TemplateQuestion toggleAlert(String answer) => _with(
    alertOn: alertOn.contains(answer)
        ? [
            for (final other in alertOn)
              if (other != answer) other,
          ]
        : [...alertOn, answer],
  );

  /// Como se guarda: sin espacios de más, y avisando solo con lo que se puede responder.
  TemplateQuestion get clean {
    final written = [for (final option in options) option.trim()];
    final possible = kind == AnswerKind.yesNo ? const [yes, no] : written;
    return _with(
      text: text.trim(),
      options: written,
      alertOn: [
        for (final answer in alertOn)
          if (possible.contains(answer.trim())) answer.trim(),
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TemplateQuestion &&
      other.id == id &&
      other.text == text &&
      other.kind == kind &&
      other.required == required &&
      _sameList(other.options, options) &&
      _sameList(other.alertOn, alertOn);

  @override
  int get hashCode => Object.hash(
    id,
    text,
    kind,
    required,
    Object.hashAll(options),
    Object.hashAll(alertOn),
  );
}

/// Lo que dice un documento: un texto, o las preguntas de un cuestionario con su
/// introducción.
class TemplateContent {
  const TemplateContent({this.body = '', this.questions = const []});

  /// El texto; en un cuestionario, una introducción que puede faltar.
  final String body;
  final List<TemplateQuestion> questions;

  /// Vale para guardarse: un cuestionario lleva preguntas completas; lo demás, texto.
  bool validFor(TemplateKind kind) => kind.questionnaire
      ? questions.isNotEmpty &&
            questions.every((question) => question.flaw == null)
      : body.trim().isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is TemplateContent &&
      other.body == body &&
      _sameList(other.questions, questions);

  @override
  int get hashCode => Object.hash(body, Object.hashAll(questions));
}
