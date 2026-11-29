// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProblemDetail _$ProblemDetailFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProblemDetail', json, ($checkedConvert) {
      final val = ProblemDetail(
        type: $checkedConvert('type', (v) => v as String?),
        title: $checkedConvert('title', (v) => v as String?),
        status: $checkedConvert('status', (v) => (v as num?)?.toInt()),
        detail: $checkedConvert('detail', (v) => v as String?),
        instance: $checkedConvert('instance', (v) => v as String?),
        code: $checkedConvert('code', (v) => v as String?),
        timestamp: $checkedConvert(
          'timestamp',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        correlationId: $checkedConvert('correlationId', (v) => v as String?),
        fieldErrors: $checkedConvert(
          'fieldErrors',
          (v) => (v as List<dynamic>?)
              ?.map((e) => FieldError.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ProblemDetailToJson(ProblemDetail instance) =>
    <String, dynamic>{
      'type': ?instance.type,
      'title': ?instance.title,
      'status': ?instance.status,
      'detail': ?instance.detail,
      'instance': ?instance.instance,
      'code': ?instance.code,
      'timestamp': ?instance.timestamp?.toIso8601String(),
      'correlationId': ?instance.correlationId,
      'fieldErrors': ?instance.fieldErrors?.map((e) => e.toJson()).toList(),
    };
