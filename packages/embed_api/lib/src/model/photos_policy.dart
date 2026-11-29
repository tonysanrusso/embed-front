//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Fotos de la sesion
enum PhotosPolicy {
  @JsonValue(r'NONE')
  NONE(r'NONE'),
  @JsonValue(r'RECOMMENDED')
  RECOMMENDED(r'RECOMMENDED'),
  @JsonValue(r'REQUIRED')
  REQUIRED(r'REQUIRED');

  const PhotosPolicy(this.value);

  final String value;

  @override
  String toString() => value;
}
