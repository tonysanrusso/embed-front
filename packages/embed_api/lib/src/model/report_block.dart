//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// SALES: ventas. PROFESSIONALS: profesionales. AGENDA: agenda y recursos. CLIENTS: clientas. COMPLIANCE: cumplimiento. CASH: caja. 
enum ReportBlock {
  @JsonValue(r'SALES')
  SALES(r'SALES'),
  @JsonValue(r'PROFESSIONALS')
  PROFESSIONALS(r'PROFESSIONALS'),
  @JsonValue(r'AGENDA')
  AGENDA(r'AGENDA'),
  @JsonValue(r'CLIENTS')
  CLIENTS(r'CLIENTS'),
  @JsonValue(r'COMPLIANCE')
  COMPLIANCE(r'COMPLIANCE'),
  @JsonValue(r'CASH')
  CASH(r'CASH');

  const ReportBlock(this.value);

  final String value;

  @override
  String toString() => value;
}
