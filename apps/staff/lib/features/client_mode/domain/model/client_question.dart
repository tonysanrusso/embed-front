/// Cómo se responde una pregunta.
enum QuestionKind {
  /// Sí o no.
  yesNo,

  /// Una opción de una lista.
  choice,

  /// Texto libre.
  text,
}

/// Una pregunta de un cuestionario: del general del centro o de las propias de un
/// tratamiento.
class ClientQuestion {
  const ClientQuestion({
    required this.id,
    required this.text,
    required this.kind,
    required this.mandatory,
    this.options = const [],
  });

  /// Lo que se guarda como respuesta a una pregunta de sí o no.
  static const yes = 'YES';
  static const no = 'NO';

  /// Con él se guarda la respuesta.
  final String id;
  final String text;
  final QuestionKind kind;

  /// Las opciones de una pregunta de lista; vacía en las demás.
  final List<String> options;

  /// Hay que responderla para poder seguir.
  final bool mandatory;

  /// [answers] trae una respuesta para esta pregunta, o no la exige.
  bool answeredIn(Map<String, String> answers) =>
      !mandatory || (answers[id]?.trim().isNotEmpty ?? false);
}
