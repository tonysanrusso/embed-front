//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// ARRIVED: la clienta llego. LINE_STARTED: empezo un servicio. LINE_FINISHED: acabo un servicio. 
enum OfflineActionType {
  @JsonValue(r'ARRIVED')
  ARRIVED(r'ARRIVED'),
  @JsonValue(r'LINE_STARTED')
  LINE_STARTED(r'LINE_STARTED'),
  @JsonValue(r'LINE_FINISHED')
  LINE_FINISHED(r'LINE_FINISHED');

  const OfflineActionType(this.value);

  final String value;

  @override
  String toString() => value;
}
