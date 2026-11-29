import '../domain/model/agenda_failure.dart';
import '../domain/model/visit_outcome.dart';

/// Cómo ha acabado una acción sobre la visita de una cita: hecha, o por qué no.
class VisitActionResult {
  const VisitActionResult.done(VisitOutcome this.outcome) : failure = null;

  const VisitActionResult.failed(AgendaFailure this.failure) : outcome = null;

  /// Cómo ha quedado la cita; `null` si la acción no se hizo.
  final VisitOutcome? outcome;

  /// Por qué no se hizo; `null` si se hizo.
  final AgendaFailure? failure;
}
