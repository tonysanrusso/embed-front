//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:embed_backoffice_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:embed_backoffice_api/src/model/administrator_invitation_request.dart';
import 'package:embed_backoffice_api/src/model/administrator_login_email_request.dart';
import 'package:embed_backoffice_api/src/model/center_administrator_response.dart';
import 'package:embed_backoffice_api/src/model/problem_detail.dart';

class BackofficeCenterAdministratorsApi {

  final Dio _dio;

  const BackofficeCenterAdministratorsApi(this._dio);

  /// Cambia el email con el que entra un administrador del centro
  /// Solo SUPERADMIN. Para el email mal escrito al dar de alta el centro, o perdido: nadie del centro puede entrar a corregirlo. El administrador pasa a entrar con el nuevo y recibe en esa direccion la invitacion para fijar su contrasena. Cambia tambien el email de su ficha de empleado; el de contacto del centro no. Si el email es el que ya tenia, no cambia nada ni se envia nada. Queda registrado en auditoria. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [employeeId] - El administrador, de los de `listCenterAdministrators`
  /// * [administratorLoginEmailRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> changeAdministratorLoginEmail({ 
    required String id,
    required String employeeId,
    required AdministratorLoginEmailRequest administratorLoginEmailRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/backoffice/centers/{id}/administrators/{employeeId}/login-email'.replaceAll('{' r'id' '}', id.toString()).replaceAll('{' r'employeeId' '}', employeeId.toString());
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
      _bodyData = jsonEncode(administratorLoginEmailRequest);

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

  /// Quien administra un centro
  /// Los empleados del centro que tienen acceso de administrador, por nombre: con que email entran y cuando entraron por ultima vez. Uno desactivado en el centro conserva su acceso, pero no puede entrar. Si el centro no existe, la lista sale vacia. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [List<CenterAdministratorResponse>] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<List<CenterAdministratorResponse>>> listCenterAdministrators({ 
    required String id,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/backoffice/centers/{id}/administrators'.replaceAll('{' r'id' '}', id.toString());
    final _options = Options(
      method: r'GET',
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    List<CenterAdministratorResponse>? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<List<CenterAdministratorResponse>, CenterAdministratorResponse>(rawData, 'List<CenterAdministratorResponse>', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<List<CenterAdministratorResponse>>(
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

  /// Envia de nuevo la invitacion a un administrador del centro
  /// Solo SUPERADMIN. Pide al gestor de identidades que vuelva a enviarle el email para fijar su contrasena, creando antes su cuenta si no la tenia. Sirve para reenviar una invitacion caducada o que no llego. Queda registrado en auditoria.  Solo mientras no haya entrado con ese email (&#x60;invitationPending&#x60;): despues, la invitacion le obligaria a cambiar una contrasena que ya tiene (&#x60;409&#x60;, &#x60;ERR-STF-4092&#x60;). Si la olvida, la recupera ella desde el acceso. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [administratorInvitationRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> reissueAdministratorInvitation({ 
    required String id,
    required AdministratorInvitationRequest administratorInvitationRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/backoffice/centers/{id}/administrator-invitations'.replaceAll('{' r'id' '}', id.toString());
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
      _bodyData = jsonEncode(administratorInvitationRequest);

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

}
