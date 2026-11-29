//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:embed_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:embed_api/src/model/device_link_request.dart';
import 'package:embed_api/src/model/device_link_response.dart';
import 'package:embed_api/src/model/pin_change_request.dart';
import 'package:embed_api/src/model/pin_login_request.dart';
import 'package:embed_api/src/model/pin_screen_response.dart';
import 'package:embed_api/src/model/problem_detail.dart';
import 'package:embed_api/src/model/session_token_response.dart';

class AppAuthApi {

  final Dio _dio;

  const AppAuthApi(this._dio);

  /// Pone o cambia tu propio PIN
  /// Cualquier empleado, para el suyo: teclea el actual y el nuevo. Quien aun no tiene PIN (un administrador que ha entrado con su cuenta) pone el nuevo sin actual. Un PIN actual que no es el suyo se rechaza (&#x60;403&#x60;, &#x60;ERR-STF-4032&#x60;) y cuenta como intento fallido; al quinto seguido queda bloqueado 5 minutos en ese dispositivo (&#x60;ERR-STF-4031&#x60;). El PIN es unico en el centro (&#x60;409&#x60;, &#x60;ERR-STF-4091&#x60;). Quien lo ha olvidado se lo pide a un administrador (&#x60;setEmployeePin&#x60;). 
  ///
  /// Parameters:
  /// * [pinChangeRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> changeOwnPin({ 
    required PinChangeRequest pinChangeRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/auth/pin';
    final _options = Options(
      method: r'PUT',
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
      _bodyData = jsonEncode(pinChangeRequest);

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

    return _response;
  }

  /// La pantalla de PIN de un dispositivo
  /// El nombre del centro al que esta vinculado el dispositivo y sus empleados activos, por nombre, para que cada uno elija el suyo antes de teclear su PIN. No necesita sesion: se identifica con el token del dispositivo. 
  ///
  /// Parameters:
  /// * [xDeviceToken] - Token del dispositivo, el que devolvio la vinculacion
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PinScreenResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PinScreenResponse>> getPinScreen({ 
    required String xDeviceToken,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/auth/pin-screen';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        r'X-Device-Token': xDeviceToken,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    PinScreenResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<PinScreenResponse, PinScreenResponse>(rawData, 'PinScreenResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PinScreenResponse>(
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

  /// Vincula este dispositivo al centro
  /// Lo hace un administrador, una vez por dispositivo, despues de identificarse en el gestor de identidades: la peticion lleva su **token de identidad**, no un token de acceso de la app. El centro es el del administrador.  El token del dispositivo solo se devuelve aqui: el servidor guarda su hash y no puede volver a mostrarlo. 
  ///
  /// Parameters:
  /// * [deviceLinkRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [DeviceLinkResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<DeviceLinkResponse>> linkDevice({ 
    required DeviceLinkRequest deviceLinkRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/auth/devices';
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
            'name': 'identityAuth',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(deviceLinkRequest);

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

    DeviceLinkResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<DeviceLinkResponse, DeviceLinkResponse>(rawData, 'DeviceLinkResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<DeviceLinkResponse>(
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

  /// Entra con PIN en un dispositivo vinculado
  /// Como entra todo el personal en el dia a dia. Tras 5 PIN fallidos seguidos, ese empleado queda bloqueado 5 minutos en ese dispositivo (&#x60;403&#x60;, &#x60;ERR-STF-4031&#x60;); en otro dispositivo puede seguir entrando, y un administrador lo desbloquea restableciendo su PIN.  La respuesta de error es la misma si el PIN es incorrecto, si el empleado no existe, esta desactivado o no tiene PIN. 
  ///
  /// Parameters:
  /// * [xDeviceToken] - Token del dispositivo, el que devolvio la vinculacion
  /// * [pinLoginRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SessionTokenResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SessionTokenResponse>> loginWithPin({ 
    required String xDeviceToken,
    required PinLoginRequest pinLoginRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/auth/pin-login';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'X-Device-Token': xDeviceToken,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(pinLoginRequest);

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

    SessionTokenResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<SessionTokenResponse, SessionTokenResponse>(rawData, 'SessionTokenResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SessionTokenResponse>(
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

  /// Abre la sesion de un administrador en un dispositivo vinculado
  /// Solo administradores. Cambia el **token de identidad** del gestor de identidades por un token de acceso de la app, igual que el que se obtiene al entrar con PIN. El dispositivo tiene que estar vinculado al centro del administrador.  La respuesta de error es la misma (&#x60;ERR-STF-401&#x60;) si nadie tiene ese email como email de acceso, si el empleado ya no es administrador o si esta desactivado. 
  ///
  /// Parameters:
  /// * [xDeviceToken] - Token del dispositivo, el que devolvio la vinculacion
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SessionTokenResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SessionTokenResponse>> openAdministratorSession({ 
    required String xDeviceToken,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/auth/session';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'X-Device-Token': xDeviceToken,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'identityAuth',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    SessionTokenResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<SessionTokenResponse, SessionTokenResponse>(rawData, 'SessionTokenResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SessionTokenResponse>(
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
