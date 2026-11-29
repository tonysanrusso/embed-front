//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// PENDING, falta. DONE, hecho. SKIPPED, el centro ha decidido no hacerlo.
enum OnboardingStepStatus {
  @JsonValue(r'PENDING')
  PENDING(r'PENDING'),
  @JsonValue(r'DONE')
  DONE(r'DONE'),
  @JsonValue(r'SKIPPED')
  SKIPPED(r'SKIPPED');

  const OnboardingStepStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
