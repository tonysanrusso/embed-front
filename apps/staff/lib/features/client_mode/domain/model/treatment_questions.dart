import 'client_question.dart';

/// Las preguntas propias de un tratamiento de la cita (por ejemplo, las del láser).
class TreatmentQuestions {
  const TreatmentQuestions({
    required this.lineId,
    required this.serviceName,
    required this.questions,
  });

  /// El servicio de la cita al que pertenecen.
  final String lineId;
  final String serviceName;
  final List<ClientQuestion> questions;
}
