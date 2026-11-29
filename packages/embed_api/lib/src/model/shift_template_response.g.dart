// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shift_template_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShiftTemplateResponse _$ShiftTemplateResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ShiftTemplateResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'name', 'segments', 'active']);
  final val = ShiftTemplateResponse(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    segments: $checkedConvert(
      'segments',
      (v) => (v as List<dynamic>)
          .map((e) => TimeRange.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    active: $checkedConvert('active', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ShiftTemplateResponseToJson(
  ShiftTemplateResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'segments': instance.segments.map((e) => e.toJson()).toList(),
  'active': instance.active,
};
