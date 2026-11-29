import 'dart:async';

import 'package:dio/dio.dart';
import 'package:embed_api/embed_api.dart';

import 'package:embed_shared/api/api_failure.dart';
import 'package:embed_shared/api/dio_failure.dart';

/// Envía en ISO 8601 los instantes que van como parámetro de consulta.
///
/// El cliente generado los pasa tal cual y la librería HTTP los escribiría con un espacio
/// entre la fecha y la hora (`2026-11-17 23:50:00Z`), que el back rechaza.
class _InstantQueryInterceptor extends Interceptor {
  const _InstantQueryInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.queryParameters = {
      for (final MapEntry(:key, :value) in options.queryParameters.entries)
        key: value is DateTime ? value.toUtc().toIso8601String() : value,
    };
    handler.next(options);
  }
}

/// Punto único por el que la app llama al back.
///
/// Envuelve el cliente generado desde el contrato: le pone los tokens y traduce cualquier
/// fallo a un [ApiFailure]. Lo usan los adaptadores de la capa `data` de cada
/// funcionalidad; ninguna pantalla lo conoce.
class ApiClient {
  ApiClient({required String baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
        ),
      ) {
    _api = EmbedApi(
      dio: _dio,
      interceptors: [_bearer, const _InstantQueryInterceptor()],
    );
  }

  // Nombres de los esquemas de seguridad del contrato (app-api.yaml). Cada operación
  // generada declara cuál exige, y el interceptor pone el token que le corresponde.
  static const _accessScheme = 'bearerAuth';
  static const _identityScheme = 'identityAuth';

  final Dio _dio;
  final _bearer = BearerAuthInterceptor();
  final _rejections = StreamController<ApiRejection>.broadcast();
  late final EmbedApi _api;

  /// Todos los errores con código que devuelve el back, según ocurren.
  Stream<ApiRejection> get rejections => _rejections.stream;

  /// Token de acceso de la app; `null` cuando no hay sesión abierta.
  void setAccessToken(String? token) => _setToken(_accessScheme, token);

  /// Token del gestor de identidades; solo vale para vincular y para abrir sesión.
  void setIdentityToken(String? token) => _setToken(_identityScheme, token);

  /// Ejecuta una operación del cliente generado y devuelve su cuerpo.
  ///
  /// Lanza siempre un [ApiFailure], nunca un error de la librería HTTP.
  Future<T> send<T>(Future<Response<T>> Function(EmbedApi api) request) async {
    try {
      final response = await request(_api);
      return response.data as T;
    } on DioException catch (error) {
      final failure = apiFailureOf(error);
      if (failure is ApiRejection) {
        _rejections.add(failure);
      }
      throw failure;
    }
  }

  /// Descarga a un fichero, sin cargarlo en memoria, lo que una operación con token de
  /// acceso devuelve como archivo. [onProgress] recibe la parte descargada, de 0 a 1, o
  /// `null` si el servidor no dice cuánto pesa.
  ///
  /// Lanza siempre un [ApiFailure], como [send].
  Future<void> download(
    String path,
    String savePath, {
    void Function(double? fraction)? onProgress,
  }) async {
    try {
      await _dio.download(
        path,
        savePath,
        // Lo mismo que declara una operación generada, para que lleve su token.
        options: Options(
          extra: {
            'secure': <Map<String, String>>[
              {'type': 'http', 'scheme': 'bearer', 'name': _accessScheme},
            ],
          },
        ),
        onReceiveProgress: onProgress == null
            ? null
            : (received, total) =>
                  onProgress(total > 0 ? received / total : null),
      );
    } on DioException catch (error) {
      final failure = apiFailureOf(error);
      if (failure is ApiRejection) {
        _rejections.add(failure);
      }
      throw failure;
    }
  }

  void close() {
    _rejections.close();
    _dio.close();
  }

  void _setToken(String scheme, String? token) {
    if (token == null) {
      _bearer.tokens.remove(scheme);
    } else {
      _bearer.tokens[scheme] = token;
    }
  }
}
