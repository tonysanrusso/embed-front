//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Por que no va a ocurrir la cita de un adelanto. CANCELLED_BY_CLIENT: la cancelo la clienta. CANCELLED_BY_CENTER: la cancelo el centro (se registro por error o no podia atenderla). NO_SHOW: la clienta no se presento. NOT_PERFORMED: vino y no se le hizo nada. 
enum DepositAppointmentEnding {
  @JsonValue(r'CANCELLED_BY_CLIENT')
  CANCELLED_BY_CLIENT(r'CANCELLED_BY_CLIENT'),
  @JsonValue(r'CANCELLED_BY_CENTER')
  CANCELLED_BY_CENTER(r'CANCELLED_BY_CENTER'),
  @JsonValue(r'NO_SHOW')
  NO_SHOW(r'NO_SHOW'),
  @JsonValue(r'NOT_PERFORMED')
  NOT_PERFORMED(r'NOT_PERFORMED');

  const DepositAppointmentEnding(this.value);

  final String value;

  @override
  String toString() => value;
}
