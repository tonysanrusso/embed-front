//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// En que papel sale el ticket. A4: una hoja, para verlo, enviarlo o archivarlo. ROLL_58 y ROLL_80: una tira del ancho que imprime una impresora de tickets de rollo de 58 u 80 mm (48 y 72 mm), tan larga como su contenido. 
enum TicketFormat {
  @JsonValue(r'A4')
  A4(r'A4'),
  @JsonValue(r'ROLL_58')
  ROLL_58(r'ROLL_58'),
  @JsonValue(r'ROLL_80')
  ROLL_80(r'ROLL_80');

  const TicketFormat(this.value);

  final String value;

  @override
  String toString() => value;
}
