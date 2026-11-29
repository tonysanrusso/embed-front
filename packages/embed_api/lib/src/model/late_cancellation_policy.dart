//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Que pasa con el adelanto si la clienta cancela tarde o no se presenta. RETAIN: el centro lo retiene como penalidad. CREDIT: pasa a saldo a favor de la clienta. 
enum LateCancellationPolicy {
  @JsonValue(r'RETAIN')
  RETAIN(r'RETAIN'),
  @JsonValue(r'CREDIT')
  CREDIT(r'CREDIT');

  const LateCancellationPolicy(this.value);

  final String value;

  @override
  String toString() => value;
}
