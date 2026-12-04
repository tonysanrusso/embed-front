//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:embed_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'dart:typed_data';
import 'package:embed_api/src/model/problem_detail.dart';
import 'package:embed_api/src/model/report_block.dart';
import 'package:embed_api/src/model/report_response.dart';
import 'package:embed_api/src/model/report_span.dart';

class AppReportsApi {

  final Dio _dio;

  const AppReportsApi(this._dio);

  /// Informe en Excel
  /// El mismo informe en un libro de Excel, para el contador: una hoja con las cifras y su comparacion, y una hoja por tabla. 
  ///
  /// Parameters:
  /// * [block] - Bloque de informes
  /// * [from] - Primer dia del periodo, en la hora local de la sede. Sin el, hoy.
  /// * [to] - Ultimo dia del periodo, incluido. Sin el, el mismo que `from`. Un periodo no pasa de un ano.
  /// * [span] - Que clase de periodo es, que decide con cual se compara. Sin el, `RANGE`. Si las fechas no son las de un dia, las de una semana o las de un mes, 422. 
  /// * [inactiveDays] - Solo en `CLIENTS`. Dias sin visita a partir de los cuales una clienta sale en la lista.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Uint8List] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Uint8List>> exportReport({ 
    required ReportBlock block,
    String? from,
    String? to,
    ReportSpan? span,
    int? inactiveDays = 90,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/reports/{block}/export'.replaceAll('{' r'block' '}', block.toString());
    final _options = Options(
      method: r'GET',
      responseType: ResponseType.bytes,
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
      if (span != null) r'span': span,
      if (inactiveDays != null) r'inactiveDays': inactiveDays,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Uint8List? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : rawData as Uint8List;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Uint8List>(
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

  /// Informe de un bloque en un periodo
  /// - &#x60;SALES&#x60;: facturacion bruta (lo cobrado en el periodo), lo devuelto en el periodo   (devoluciones parciales y anulaciones, que son las notas de credito) y facturacion   neta, con su base e impuesto netos; bruto de servicios y de productos; ticket medio;   descuentos; adelantos cobrados, devueltos y retenidos; comprobantes emitidos y ventas   pendientes de comprobante; por metodo de pago, categoria y servicio. - &#x60;PROFESSIONALS&#x60;: facturacion generada, servicios, ticket medio y ocupacion (horas   con cita respecto a horas de turno), por profesional. - &#x60;AGENDA&#x60;: citas realizadas, canceladas a tiempo, canceladas tarde y faltas, con sus   porcentajes; ocupacion de cabinas y de equipos respecto a las horas de apertura. - &#x60;CLIENTS&#x60;: nuevas y recurrentes; ventas a clientas de paso; clientas sin visita desde   hace mas de &#x60;inactiveDays&#x60; dias y sin cita por delante. - &#x60;COMPLIANCE&#x60;: pasos omitidos con su motivo y notas de sesion pendientes, por   profesional; accesos a fichas clinicas por empleado. - &#x60;CASH&#x60;: historial de cierres, con diferencias y responsable. 
  ///
  /// Parameters:
  /// * [block] - Bloque de informes
  /// * [from] - Primer dia del periodo, en la hora local de la sede. Sin el, hoy.
  /// * [to] - Ultimo dia del periodo, incluido. Sin el, el mismo que `from`. Un periodo no pasa de un ano.
  /// * [span] - Que clase de periodo es, que decide con cual se compara. Sin el, `RANGE`. Si las fechas no son las de un dia, las de una semana o las de un mes, 422. 
  /// * [inactiveDays] - Solo en `CLIENTS`. Dias sin visita a partir de los cuales una clienta sale en la lista.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ReportResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ReportResponse>> getReport({ 
    required ReportBlock block,
    String? from,
    String? to,
    ReportSpan? span,
    int? inactiveDays = 90,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/app/reports/{block}'.replaceAll('{' r'block' '}', block.toString());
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
      if (span != null) r'span': span,
      if (inactiveDays != null) r'inactiveDays': inactiveDays,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ReportResponse? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ReportResponse, ReportResponse>(rawData, 'ReportResponse', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ReportResponse>(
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
