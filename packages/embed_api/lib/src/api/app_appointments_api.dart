//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:embed_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:embed_api/src/model/appointment_cancellation_request.dart';
import 'package:embed_api/src/model/appointment_not_performed_request.dart';
import 'package:embed_api/src/model/appointment_request.dart';
import 'package:embed_api/src/model/appointment_response.dart';
import 'package:embed_api/src/model/deposit_deadline_request.dart';
import 'package:embed_api/src/model/line_not_performed_request.dart';
import 'package:embed_api/src/model/line_start_request.dart';
import 'package:embed_api/src/model/problem_detail.dart';
import 'package:embed_api/src/model/recurring_appointment_request.dart';
import 'package:embed_api/src/model/recurring_appointment_response.dart';

class AppAppointmentsApi {

  final Dio _dio;

  const AppAppointmentsApi(this._dio);

  /// Reserva una cita
  /// Administradores, recepcion y profesionales con el permiso expreso de agenda (&#x60;schedulingPermission&#x60;). Una cita tiene uno o varios servicios (lineas), que pueden ser con profesionales distintas y encadenados: una linea sin hora empieza cuando acaba la anterior.  Cada linea fija su precio al reservar, segun la profesional. El servidor calcula la duracion, las fases y los equipos a partir del catalogo.  No se guarda si, durante algun servicio y su limpieza, el centro esta cerrado (&#x60;ERR-APT-4222&#x60;), la profesional esta fuera de turno (&#x60;ERR-APT-4225&#x60;), ella, la cabina o un equipo estan bloqueados (&#x60;ERR-APT-4226&#x60;), o alguno de ellos ya esta en otra cita (&#x60;409&#x60;, &#x60;ERR-APT-409&#x60;). Si dos dispositivos reservan el mismo hueco a la vez, solo se guarda una.  Si algun servicio pide adelanto, la cita queda &#x60;PENDING_DEPOSIT&#x60; y el hueco se guarda el plazo configurado por el centro. 
  ///
  /// Parameters:
  /// * [appointmentRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> bookAppointment({ 
    required AppointmentRequest appointmentRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments';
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
      _bodyData = jsonEncode(appointmentRequest);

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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Reserva una cita que se repite
  /// Administradores, recepcion y profesionales con el permiso expreso de agenda. Repite la cita cada N semanas, a la misma hora local, un numero de veces. Cada cita se valida por separado: las que no caben no se reservan y se devuelven en &#x60;skipped&#x60; con su motivo. Si no cabe ninguna, no se reserva nada. 
  ///
  /// Parameters:
  /// * [recurringAppointmentRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [RecurringAppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<RecurringAppointmentResponse>> bookRecurringAppointment({ 
    required RecurringAppointmentRequest recurringAppointmentRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/recurring';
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
      _bodyData = jsonEncode(recurringAppointmentRequest);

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

    RecurringAppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<RecurringAppointmentResponse, RecurringAppointmentResponse>(rawData, 'RecurringAppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<RecurringAppointmentResponse>(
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

  /// Atencion sin cita
  /// Administradores, recepcion y profesionales con el permiso expreso de agenda (\&quot;Atender ahora\&quot;). Crea una cita que empieza en este momento, salvo que la primera linea traiga otra hora, con la clienta ya en el centro: nace en &#x60;ARRIVED&#x60; y no espera adelanto. Se valida y ocupa la agenda igual que una cita reservada.  Empieza ahora: como mucho 30 minutos antes o despues de este momento (las horas que da &#x60;findAppointmentSlots&#x60; con &#x60;fromNow&#x60;). Si no, &#x60;ERR-APT-4235&#x60;: para otra hora se le da cita.  &#x60;clientId&#x60; es opcional: la clienta puede ser de paso si ninguno de sus servicios exige registro. 
  ///
  /// Parameters:
  /// * [appointmentRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> bookWalkIn({ 
    required AppointmentRequest appointmentRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/walk-in';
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
      _bodyData = jsonEncode(appointmentRequest);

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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Cancela una cita
  /// Administradores y recepcion. Deja libre todo lo que la cita ocupaba. Hay que decir de quien parte (&#x60;cause&#x60;).  Si la cancela la clienta (&#x60;CLIENT&#x60;), solo antes de que llegue. El servidor decide si es tardia, segun la antelacion configurada por el centro (&#x60;lateCancellationFrom&#x60;), y entonces le cuenta como falta.  Si es cosa del centro (&#x60;CENTER&#x60;: se registro por error, esta repetida o no puede atenderla), tambien con la clienta ya marcada como llegada, mientras no se haya empezado ni resuelto ningun servicio ni se haya cobrado; asi se quita una atencion sin cita (&#x60;WALK_IN&#x60;) registrada por error. Nunca es tardia ni cuenta como falta, y lleva siempre su motivo.  Si la clienta ya esta en el centro y se va sin que se le haga nada, no es una cancelacion: &#x60;markAppointmentNotPerformed&#x60;. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [appointmentCancellationRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> cancelAppointment({ 
    required String id,
    required AppointmentCancellationRequest appointmentCancellationRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/cancellation'.replaceAll('{' r'id' '}', id.toString());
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
      _bodyData = jsonEncode(appointmentCancellationRequest);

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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// La clienta confirma que viene
  /// Administradores y recepcion. De &#x60;BOOKED&#x60; a &#x60;CONFIRMED&#x60;.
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
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> confirmAppointment({ 
    required String id,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/confirmation'.replaceAll('{' r'id' '}', id.toString());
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Amplia el plazo del adelanto
  /// Administradores y recepcion. Solo en una cita &#x60;PENDING_DEPOSIT&#x60;. Al vencer el plazo la cita no se cancela sola: recepcion libera el hueco cancelandola, o lo amplia aqui. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [depositDeadlineRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> extendDepositDeadline({ 
    required String id,
    required DepositDeadlineRequest depositDeadlineRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/deposit-deadline'.replaceAll('{' r'id' '}', id.toString());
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
      _bodyData = jsonEncode(depositDeadlineRequest);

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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Finaliza un servicio
  /// Lo finaliza la profesional del servicio, o un administrador o recepcion en su nombre. Guarda la hora real de fin. Cuando no queda ningun servicio por hacer, la visita pasa sola a &#x60;COMPLETED&#x60;. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [lineId] - Identificador del servicio (linea) dentro de la cita
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> finishAppointmentLine({ 
    required String id,
    required String lineId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/lines/{lineId}/finish'.replaceAll('{' r'id' '}', id.toString()).replaceAll('{' r'lineId' '}', lineId.toString());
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Citas de un periodo de la agenda
  /// Las citas que caen entre dos fechas, en la hora local de la sede, por hora de inicio. Con ellas la app pinta las vistas de dia y de semana, por profesional o por cabina. El periodo abarca 62 dias como mucho. 
  ///
  /// Parameters:
  /// * [from] - Primer dia del periodo
  /// * [to] - Ultimo dia del periodo, incluido
  /// * [professionalId] - Solo las citas con algun servicio de esa profesional
  /// * [roomId] - Solo las citas con algun servicio en esa cabina
  /// * [includeCancelled] - Incluir las canceladas y las que no se presentaron, que ya no ocupan agenda
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [List<AppointmentResponse>] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<List<AppointmentResponse>>> listAppointments({ 
    required String from,
    required String to,
    String? professionalId,
    String? roomId,
    bool? includeCancelled = false,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments';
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
      r'from': from,
      r'to': to,
      if (professionalId != null) r'professionalId': professionalId,
      if (roomId != null) r'roomId': roomId,
      if (includeCancelled != null) r'includeCancelled': includeCancelled,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    List<AppointmentResponse>? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<List<AppointmentResponse>, AppointmentResponse>(rawData, 'List<AppointmentResponse>', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<List<AppointmentResponse>>(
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

  /// La clienta ha llegado
  /// Administradores y recepcion, y tambien quien atiende alguno de los servicios de la cita: sin nadie en recepcion, sin esto no podria empezar el suyo. Quien no lleva la recepcion ni atiende en ella recibe &#x60;ERR-APT-4032&#x60;. De &#x60;BOOKED&#x60; o &#x60;CONFIRMED&#x60; a &#x60;ARRIVED&#x60;. 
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
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> markAppointmentArrived({ 
    required String id,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/arrival'.replaceAll('{' r'id' '}', id.toString());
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Un servicio no se realiza
  /// Lo marca la profesional del servicio, o un administrador o recepcion, con el motivo. El servicio sale del importe de la cita y deja libre lo que ocupaba. Antes de que la clienta llegue no se marca: se quita de la cita cambiandola. Si era el ultimo por resolver y no se hizo ninguno, la visita queda como &#x60;NOT_PERFORMED&#x60;. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [lineId] - Identificador del servicio (linea) dentro de la cita
  /// * [lineNotPerformedRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> markAppointmentLineNotPerformed({ 
    required String id,
    required String lineId,
    required LineNotPerformedRequest lineNotPerformedRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/lines/{lineId}/not-performed'.replaceAll('{' r'id' '}', id.toString()).replaceAll('{' r'lineId' '}', lineId.toString());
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
      _bodyData = jsonEncode(lineNotPerformedRequest);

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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// La clienta no se presento
  /// Administradores y recepcion. De &#x60;BOOKED&#x60; o &#x60;CONFIRMED&#x60; a &#x60;NO_SHOW&#x60;. La cita deja libre lo que ocupaba y suma una falta a la ficha de la clienta. 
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
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> markAppointmentNoShow({ 
    required String id,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/no-show'.replaceAll('{' r'id' '}', id.toString());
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// La clienta se va sin que se le haga nada
  /// Administradores y recepcion. Con la clienta en el centro y antes de empezar ningun servicio: ninguno de los que le quedaban se realiza, todos con el mismo motivo, y la visita queda como &#x60;NOT_PERFORMED&#x60;, que no cuenta como visita atendida ni como falta. Deja libre lo que ocupaba. Si tenia pagado un adelanto queda por decidir (&#x60;listUndecidedDeposits&#x60;); lo que ya se le hubiera cobrado se devuelve en caja. Con algun servicio empezado o hecho, lo que no se hace se marca servicio a servicio (&#x60;markAppointmentLineNotPerformed&#x60;). 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [appointmentNotPerformedRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> markAppointmentNotPerformed({ 
    required String id,
    required AppointmentNotPerformedRequest appointmentNotPerformedRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/not-performed'.replaceAll('{' r'id' '}', id.toString());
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
      _bodyData = jsonEncode(appointmentNotPerformedRequest);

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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Cambia una cita
  /// Administradores, recepcion y profesionales con el permiso expreso de agenda (&#x60;schedulingPermission&#x60;). Sirve para moverla (al arrastrarla en la agenda) y para cambiar sus servicios, su profesional o su cabina. Se envian todas las lineas: las que traen &#x60;id&#x60; se conservan, las que no lo traen son nuevas y las que faltan se quitan. Se valida igual que al reservar. La clienta no cambia.  Una linea que conserva su servicio y su profesional conserva el precio que se fijo al reservar; si cambia alguno de los dos, se le pone el precio actual.  Solo mientras no ha empezado ningun servicio. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [appointmentRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> rescheduleAppointment({ 
    required String id,
    required AppointmentRequest appointmentRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}'.replaceAll('{' r'id' '}', id.toString());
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
      _bodyData = jsonEncode(appointmentRequest);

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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Empieza un servicio
  /// Lo inicia la profesional del servicio, o un administrador o recepcion en su nombre. La clienta tiene que haber llegado. Guarda la hora real de inicio, y la visita pasa a &#x60;IN_PROGRESS&#x60; con el primer servicio. Los demas servicios de la cita no se ven afectados.  Si la clienta tiene alertas activas, hay que enviar &#x60;alertsAcknowledged&#x60;: quien lo inicia confirma que se han tenido en cuenta. Sin ello el servicio no empieza (&#x60;422&#x60;, &#x60;ERR-CLN-4230&#x60;).  Un servicio con consentimiento (&#x60;requiresConsent&#x60;) tiene tres reglas mas, que ningun rol puede saltarse:  - Solo lo inicia la profesional que lo realiza (&#x60;403&#x60;, &#x60;ERR-APT-4031&#x60;). - Su consentimiento tiene que estar firmado en la tablet para ese servicio en esa   cita (&#x60;422&#x60;, &#x60;ERR-APT-4229&#x60;). - Lo confirma con su &#x60;pin&#x60;, que equivale a su firma: el consentimiento guarda su   nombre, su numero de colegiatura y la hora, y se cierra en PDF. Un PIN que no es el   suyo se rechaza (&#x60;403&#x60;, &#x60;ERR-STF-4032&#x60;) y cuenta para el bloqueo por intentos. 
  ///
  /// Parameters:
  /// * [id] - Identificador del recurso (UUID)
  /// * [lineId] - Identificador del servicio (linea) dentro de la cita
  /// * [lineStartRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> startAppointmentLine({ 
    required String id,
    required String lineId,
    LineStartRequest? lineStartRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/lines/{lineId}/start'.replaceAll('{' r'id' '}', id.toString()).replaceAll('{' r'lineId' '}', lineId.toString());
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
      _bodyData = jsonEncode(lineStartRequest);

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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Se confirmo por error
  /// Administradores y recepcion. De &#x60;CONFIRMED&#x60; a &#x60;BOOKED&#x60;: vuelve a estar sin confirmar. Queda en el historial de la cita. 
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
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> unconfirmAppointment({ 
    required String id,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/confirmation'.replaceAll('{' r'id' '}', id.toString());
    final _options = Options(
      method: r'DELETE',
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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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

  /// Se marco como llegada por error
  /// Quien pudo marcar la llegada: administradores y recepcion, o quien atiende alguno de los servicios de la cita (&#x60;ERR-APT-4032&#x60; si no). De &#x60;ARRIVED&#x60; a como estaba al llegar, &#x60;BOOKED&#x60; o &#x60;CONFIRMED&#x60;; desde ahi se puede cancelar o marcar como falta. Solo mientras no se haya empezado ni resuelto ningun servicio ni se haya cobrado. Una atencion sin cita no se deja como no llegada: se cancela (&#x60;cancelAppointment&#x60;). Queda en el historial de la cita. 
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
  /// Returns a [Future] containing a [Response] with a [AppointmentResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AppointmentResponse>> undoAppointmentArrival({ 
    required String id,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/appointments/{id}/arrival'.replaceAll('{' r'id' '}', id.toString());
    final _options = Options(
      method: r'DELETE',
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

    AppointmentResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AppointmentResponse, AppointmentResponse>(rawData, 'AppointmentResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AppointmentResponse>(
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
