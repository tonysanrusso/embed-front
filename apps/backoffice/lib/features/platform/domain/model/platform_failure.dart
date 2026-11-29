/// Por qué no ha salido algo de la configuración de la plataforma.
enum PlatformFailureReason {
  /// No se ha llegado al servidor.
  unreachable,

  /// El servidor no acepta esa versión.
  invalid,

  /// Quien tiene la sesión no puede cambiarla.
  forbidden,

  unexpected,
}

class PlatformFailure implements Exception {
  const PlatformFailure(this.reason);

  final PlatformFailureReason reason;

  @override
  String toString() => 'PlatformFailure(${reason.name})';
}
