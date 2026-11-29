//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// RECORD, la ficha entera. DOCUMENT, un documento firmado. NOTE o PHOTO, ese elemento.
enum ClinicalResource {
  @JsonValue(r'RECORD')
  RECORD(r'RECORD'),
  @JsonValue(r'DOCUMENT')
  DOCUMENT(r'DOCUMENT'),
  @JsonValue(r'QUESTIONNAIRE')
  QUESTIONNAIRE(r'QUESTIONNAIRE'),
  @JsonValue(r'NOTE')
  NOTE(r'NOTE'),
  @JsonValue(r'PHOTO')
  PHOTO(r'PHOTO');

  const ClinicalResource(this.value);

  final String value;

  @override
  String toString() => value;
}
