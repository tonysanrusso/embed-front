//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// TABLET es la app nativa; WEB, un navegador de ordenador.
enum DeviceType {
  @JsonValue(r'TABLET')
  TABLET(r'TABLET'),
  @JsonValue(r'WEB')
  WEB(r'WEB');

  const DeviceType(this.value);

  final String value;

  @override
  String toString() => value;
}
