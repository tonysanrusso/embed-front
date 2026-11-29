//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:embed_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:embed_api/src/model/affected_appointment_response.dart';
import 'package:embed_api/src/model/day_review_item_response.dart';
import 'package:embed_api/src/model/problem_detail.dart';

class AppAgendaReviewApi {

  final Dio _dio;

  const AppAgendaReviewApi(this._dio);

  /// Revision del dia
  /// Administradores y recepcion. Las citas de ese dia que aun no han llegado y tienen algo que se puede adelantar: ficha incompleta, adelanto sin pagar, clienta nueva o sin confirmar. Una cita sin nada pendiente no sale. Sin &#x60;date&#x60;, las de hoy. 
  ///
  /// Parameters:
  /// * [date] - El dia, en la hora local de la sede. Sin el, hoy.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [List<DayReviewItemResponse>] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<List<DayReviewItemResponse>>> getDayReview({ 
    String? date,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/day-review';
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

    final _queryParameters = <String, dynamic>{
      if (date != null) r'date': date,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    List<DayReviewItemResponse>? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<List<DayReviewItemResponse>, DayReviewItemResponse>(rawData, 'List<DayReviewItemResponse>', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<List<DayReviewItemResponse>>(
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

  /// Citas que un cambio ha dejado sin sitio
  /// Administradores y recepcion. Cambiar un horario, anadir una excepcion o bloquear una cabina, un equipo o a una profesional no se impide aunque haya citas reservadas. Aqui salen las que han quedado fuera de turno, con el centro cerrado o sobre un bloqueo, para reasignarlas a otra profesional (&#x60;getAvailability&#x60;) o moverlas (&#x60;rescheduleAppointment&#x60;). Sin fechas, las dos proximas semanas. 
  ///
  /// Parameters:
  /// * [from] - Primer dia. Sin el, hoy.
  /// * [to] - Ultimo dia, incluido. Sin el, dos semanas despues de `from`. Como mucho 62 dias.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [List<AffectedAppointmentResponse>] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<List<AffectedAppointmentResponse>>> listAffectedAppointments({ 
    String? from,
    String? to,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/agenda/affected-appointments';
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

    final _queryParameters = <String, dynamic>{
      if (from != null) r'from': from,
      if (to != null) r'to': to,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    List<AffectedAppointmentResponse>? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<List<AffectedAppointmentResponse>, AffectedAppointmentResponse>(rawData, 'List<AffectedAppointmentResponse>', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<List<AffectedAppointmentResponse>>(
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
