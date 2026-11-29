/// Por qué no ha salido bien una llamada al back.
sealed class ApiFailure implements Exception {
  const ApiFailure();
}

/// El back ha respondido con un error de los suyos (`ProblemDetail`).
///
/// Sobre lo que se decide es el [code] (`ERR-XXX-NNN`), nunca el estado HTTP.
final class ApiRejection extends ApiFailure {
  const ApiRejection(this.code);

  final String code;

  @override
  String toString() => 'ApiRejection($code)';
}

/// No se ha llegado al back: sin conexión o sin respuesta a tiempo.
final class ApiUnreachable extends ApiFailure {
  const ApiUnreachable();

  @override
  String toString() => 'ApiUnreachable()';
}

/// Una respuesta que no se entiende: ni éxito ni un error con código.
final class ApiUnexpected extends ApiFailure {
  const ApiUnexpected();

  @override
  String toString() => 'ApiUnexpected()';
}
