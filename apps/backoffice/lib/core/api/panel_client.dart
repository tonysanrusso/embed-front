import 'dart:async';

import 'package:dio/dio.dart';
import 'package:embed_backoffice_api/embed_backoffice_api.dart';
import 'package:embed_shared/api/api_failure.dart';
import 'package:embed_shared/api/dio_failure.dart';

/// Punto único por el que el panel llama al back.
///
/// Envuelve el cliente generado desde el contrato del panel: le pone los tokens y traduce
/// cualquier fallo a un [ApiFailure]. Lo usan los adaptadores de la capa `data` de cada
/// funcionalidad; ninguna pantalla lo conoce.
class PanelClient {
  PanelClient({required String baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
        ),
      ) {
    _api = EmbedBackofficeApi(dio: _dio, interceptors: [_bearer]);
  }

  // Nombres de los esquemas de seguridad del contrato (backoffice-api.yaml). Cada
  // operación generada declara cuál exige, y el interceptor pone el token que le toca.
  static const _accessScheme = 'bearerAuth';
  static const _identityScheme = 'identityAuth';

  final Dio _dio;
  final _bearer = BearerAuthInterceptor();
  final _rejections = StreamController<ApiRejection>.broadcast();
  late final EmbedBackofficeApi _api;

  /// Todos los errores con código que devuelve el back, según ocurren.
  Stream<ApiRejection> get rejections => _rejections.stream;

  /// Token de acceso del panel; `null` cuando no hay sesión abierta.
  void setAccessToken(String? token) => _setToken(_accessScheme, token);

  /// Token del gestor de identidades; solo vale para abrir la sesión.
  void setIdentityToken(String? token) => _setToken(_identityScheme, token);

  /// Ejecuta una operación del cliente generado y devuelve su cuerpo.
  ///
  /// Lanza siempre un [ApiFailure], nunca un error de la librería HTTP.
  Future<T> send<T>(
    Future<Response<T>> Function(EmbedBackofficeApi api) request,
  ) async {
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
