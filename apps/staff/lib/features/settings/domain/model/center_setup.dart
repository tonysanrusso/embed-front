/// Un paso de la puesta en marcha del centro, en su orden.
enum SetupStep {
  businessData,
  centerType,
  openingHours,
  resources,
  catalog,
  team,
  documents,
  cash,
  privacyPolicy,
}

/// En qué está un paso.
enum SetupStatus {
  pending,
  done,

  /// El centro ha dicho que no lo va a hacer.
  skipped,
}

/// Un paso con lo que se puede hacer con él.
class SetupStepState {
  const SetupStepState({
    required this.step,
    required this.status,
    required this.minimum,
    required this.manual,
    required this.skippable,
  });

  final SetupStep step;
  final SetupStatus status;

  /// Hace falta para empezar a dar citas.
  final bool minimum;

  /// No deja rastro: se marca a mano. Los demás se dan por hechos solos, cuando el centro
  /// tiene configurado lo que piden.
  final bool manual;

  /// Es opcional: se puede decir que no se va a hacer.
  final bool skippable;
}

/// Por dónde va la puesta en marcha.
class SetupProgress {
  const SetupProgress({
    required this.steps,
    required this.percent,
    required this.readyToBook,
  });

  final List<SetupStepState> steps;

  /// Pasos hechos o descartados, de 0 a 100.
  final int percent;

  /// El centro ya tiene lo mínimo para dar citas.
  final bool readyToBook;

  /// Lo que falta para poder dar citas, en su orden.
  List<SetupStep> get missingToBook => [
    for (final state in steps)
      if (state.minimum && state.status == SetupStatus.pending) state.step,
  ];
}

/// Un servicio habitual que la plataforma propone, con su duración orientativa.
class BaseService {
  const BaseService({
    required this.id,
    required this.category,
    required this.name,
    required this.durationMinutes,
  });

  final String id;

  /// La categoría en la que se crearía.
  final String category;
  final String name;
  final int durationMinutes;
}

/// Lo que se elige del catálogo base: qué servicios, a qué precio y quién los hace.
class BaseCatalogChoice {
  const BaseCatalogChoice({
    required this.prices,
    required this.professionalIds,
  });

  /// El precio de cada servicio elegido, por su identificador; `null` si aún no vale.
  final Map<String, double?> prices;

  /// Quiénes los hacen. Sin nadie se crean, pero no se pueden reservar.
  final Set<String> professionalIds;

  /// Se puede adoptar: hay algo elegido y todo lo elegido tiene su precio.
  bool get valid =>
      prices.isNotEmpty &&
      prices.values.every((price) => price != null && price >= 0);
}
