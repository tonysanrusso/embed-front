/// Lo que la clienta ha respondido al rellenar el cuestionario entero. Espera a su firma,
/// que va al final: hasta entonces no se guarda.
class QuestionnaireAnswers {
  const QuestionnaireAnswers({required this.general, required this.treatments});

  /// Sus respuestas al cuestionario general del centro, por pregunta.
  final Map<String, String> general;

  /// Sus respuestas a las preguntas de cada tratamiento, por servicio de la cita.
  final Map<String, Map<String, String>> treatments;

  /// Cuántas preguntas ha respondido en total.
  int get count => treatments.values.fold(
    general.length,
    (total, answers) => total + answers.length,
  );
}
