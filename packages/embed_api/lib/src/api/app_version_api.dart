//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:embed_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:embed_api/src/model/app_platform.dart';
import 'package:embed_api/src/model/app_version_policy_response.dart';
import 'package:embed_api/src/model/problem_detail.dart';

class AppVersionApi {

  final Dio _dio;

  const AppVersionApi(this._dio);

  /// Version minima de la app que el servidor admite
  /// La app lo consulta al abrirse, antes de pedir el PIN. Si su version es anterior a la minima, pide actualizar y no deja continuar. No necesita sesion ni dispositivo vinculado: una tablet sin vincular tambien tiene que saber si esta al dia. 
  ///
  /// Parameters:
  /// * [platform] - Para que plataforma esta hecha la app que pregunta
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppVersionPolicyResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppVersionPolicyResponse>> getAppVersionPolicy({ 
    required AppPlatform platform,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/version-policy';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      r'platform': platform,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AppVersionPolicyResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppVersionPolicyResponse, AppVersionPolicyResponse>(rawData, 'AppVersionPolicyResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppVersionPolicyResponse>(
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
