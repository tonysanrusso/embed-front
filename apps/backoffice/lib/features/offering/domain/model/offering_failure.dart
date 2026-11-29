/// Por qué no ha salido algo de lo que se ofrece a los centros.
enum OfferingFailureReason {
  /// No se ha llegado al servidor.
  unreachable,

  /// Ya hay otro con ese nombre (o, en un término, con ese singular).
  nameTaken,

  /// El servidor no acepta esos datos.
  invalid,

  unexpected,
}

class OfferingFailure implements Exception {
  const OfferingFailure(this.reason);

  final OfferingFailureReason reason;

  @override
  String toString() => 'OfferingFailure(${reason.name})';
}
