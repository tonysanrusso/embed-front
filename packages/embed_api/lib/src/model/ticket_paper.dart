//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// El ancho del rollo de la impresora de tickets. De el sale el formato en el que se pide el ticket (`TicketFormat`). 
enum TicketPaper {
  @JsonValue(r'ROLL_58')
  ROLL_58(r'ROLL_58'),
  @JsonValue(r'ROLL_80')
  ROLL_80(r'ROLL_80');

  const TicketPaper(this.value);

  final String value;

  @override
  String toString() => value;
}
