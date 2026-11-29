import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_failure.dart';

/// Traduce un fallo de la librería HTTP al fallo que entiende el resto del código.
///
/// El back responde sus errores con un `ProblemDetail` que lleva un `code`
/// (`ERR-XXX-NNN`): si viene, es un rechazo con ese código. Si no ha habido respuesta, no
/// se ha llegado al back. Lo demás no debería ocurrir.
///
/// Las pantallas solo dicen «no se ha podido…»; el porqué se deja en la consola en
/// desarrollo, con el `correlationId` del back cuando lo hay, para buscarlo en sus trazas.
ApiFailure apiFailureOf(DioException error) {
  final problem = _problemOf(error.response?.data);
  final code = problem?['code'];
  if (code is String) {
    _trace(error, '${error.response?.statusCode} $code', [
      'correlationId ${problem?['correlationId']}',
    ]);
    return ApiRejection(code);
  }
  switch (error.type) {
    case DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout:
      // No llega al back, así que en sus trazas no hay nada: solo queda aquí.
      _trace(error, 'sin respuesta del back (${error.type.name})', [
        '${error.message ?? error.error}',
      ]);
      return const ApiUnreachable();
    default:
      _trace(error, 'respuesta inesperada', [
        '${error.response?.statusCode ?? error.type.name}',
        '${error.error ?? error.message}',
        '${error.stackTrace}',
      ]);
      return const ApiUnexpected();
  }
}

/// Deja en la consola de `flutter run` (y en `adb logcat`, etiqueta `flutter`) qué petición
/// ha fallado y por qué. Solo en desarrollo: en producción no se escriben rutas ni errores.
void _trace(DioException error, String what, List<String> details) {
  if (kDebugMode) {
    final request = error.requestOptions;
    debugPrint(
      [
        'embed.api · ${request.method} ${request.uri} → $what',
        ...details.map((detail) => '  $detail'),
      ].join('\n'),
    );
  }
}

/// El cuerpo de un error del back; `null` si no es uno de los suyos (una página de error de
/// un proxy, por ejemplo).
Map<String, dynamic>? _problemOf(Object? body) {
  try {
    // Una operación que devuelve un archivo trae también su error en bytes.
    final json = switch (body) {
      final String text => jsonDecode(text),
      final List<int> bytes => jsonDecode(utf8.decode(bytes)),
      _ => body,
    };
    return json is Map<String, dynamic> ? json : null;
  } on Object {
    return null;
  }
}
