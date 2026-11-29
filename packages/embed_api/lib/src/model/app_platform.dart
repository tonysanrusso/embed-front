//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// ANDROID es la app nativa de la tablet; WEB, la version para navegador.
enum AppPlatform {
  @JsonValue(r'ANDROID')
  ANDROID(r'ANDROID'),
  @JsonValue(r'WEB')
  WEB(r'WEB');

  const AppPlatform(this.value);

  final String value;

  @override
  String toString() => value;
}
