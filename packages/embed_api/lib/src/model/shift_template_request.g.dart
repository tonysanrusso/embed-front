// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shift_template_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShiftTemplateRequest _$ShiftTemplateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ShiftTemplateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'segments']);
  final val = ShiftTemplateRequest(
    name: $checkedConvert('name', (v) => v as String),
    segments: $checkedConvert(
      'segments',
      (v) => (v as List<dynamic>)
          .map((e) => TimeRange.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    active: $checkedConvert('active', (v) => v as bool? ?? true),
  );
  return val;
});

Map<String, dynamic> _$ShiftTemplateRequestToJson(
  ShiftTemplateRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'segments': instance.segments.map((e) => e.toJson()).toList(),
  'active': ?instance.active,
};
