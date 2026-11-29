//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// YES_NO, si o no. CHOICE, una opcion de una lista. TEXT, texto libre.
enum QuestionType {
  @JsonValue(r'YES_NO')
  YES_NO(r'YES_NO'),
  @JsonValue(r'CHOICE')
  CHOICE(r'CHOICE'),
  @JsonValue(r'TEXT')
  TEXT(r'TEXT');

  const QuestionType(this.value);

  final String value;

  @override
  String toString() => value;
}
