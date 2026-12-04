//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Que clase de periodo se pide, que decide con cual se compara cada cifra. Lo dice la app porque unas mismas fechas pueden ser lo que va de semana o lo que va de mes. DAY: un dia, que se compara con el mismo dia de la semana anterior. WEEK: una semana o lo que va de ella (hasta siete dias), con los mismos dias de la semana anterior. MONTH: un mes o lo que va de el (fechas de un mismo mes), con los mismos dias del mes anterior; el mes entero, con el anterior entero. RANGE: unas fechas cualesquiera, con las de la misma duracion que acaban justo antes. 
enum ReportSpan {
  @JsonValue(r'DAY')
  DAY(r'DAY'),
  @JsonValue(r'WEEK')
  WEEK(r'WEEK'),
  @JsonValue(r'MONTH')
  MONTH(r'MONTH'),
  @JsonValue(r'RANGE')
  RANGE(r'RANGE');

  const ReportSpan(this.value);

  final String value;

  @override
  String toString() => value;
}
