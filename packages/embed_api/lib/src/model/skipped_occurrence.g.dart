// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skipped_occurrence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SkippedOccurrence _$SkippedOccurrenceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SkippedOccurrence', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['startsAt', 'code', 'reason']);
      final val = SkippedOccurrence(
        startsAt: $checkedConvert(
          'startsAt',
          (v) => DateTime.parse(v as String),
        ),
        code: $checkedConvert('code', (v) => v as String),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SkippedOccurrenceToJson(SkippedOccurrence instance) =>
    <String, dynamic>{
      'startsAt': instance.startsAt.toIso8601String(),
      'code': instance.code,
      'reason': instance.reason,
    };
