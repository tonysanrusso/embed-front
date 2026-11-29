//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:embed_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:embed_api/src/model/offline_sync_request.dart';
import 'package:embed_api/src/model/offline_sync_response.dart';
import 'package:embed_api/src/model/problem_detail.dart';

class AppOfflineApi {

  final Dio _dio;

  const AppOfflineApi(this._dio);

  /// Sincroniza lo registrado sin conexion
  /// Aplica las acciones en el orden en que ocurrieron, cada una por separado: una que no puede aplicarse no impide las demas, y vuelve como &#x60;REJECTED&#x60; con su motivo para que la app avise. Las reglas son las mismas que con conexion: cada profesional avanza su servicio, recepcion puede hacerlo en su nombre, y un servicio con consentimiento solo lo inicia su profesional, con su PIN y con el consentimiento firmado (criterio 6).  Es seguro repetir el envio: cada accion se identifica por su &#x60;id&#x60; y no se aplica dos veces. Si mientras la tablet estaba sin conexion alguien ya hizo lo mismo desde otra, la accion cuenta como aplicada.  Las acciones se aplican en nombre de quien tiene la sesion abierta en la tablet. 
  ///
  /// Parameters:
  /// * [offlineSyncRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [OfflineSyncResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<OfflineSyncResponse>> syncOfflineActions({ 
    required OfflineSyncRequest offlineSyncRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/offline/actions';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(offlineSyncRequest);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    OfflineSyncResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<OfflineSyncResponse, OfflineSyncResponse>(rawData, 'OfflineSyncResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<OfflineSyncResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
