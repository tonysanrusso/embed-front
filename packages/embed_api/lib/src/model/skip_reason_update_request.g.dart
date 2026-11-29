// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skip_reason_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SkipReasonUpdateRequest _$SkipReasonUpdateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SkipReasonUpdateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['description']);
  final val = SkipReasonUpdateRequest(
    description: $checkedConvert('description', (v) => v as String),
    active: $checkedConvert('active', (v) => v as bool? ?? true),
  );
  return val;
});

Map<String, dynamic> _$SkipReasonUpdateRequestToJson(
  SkipReasonUpdateRequest instance,
) => <String, dynamic>{
  'description': instance.description,
  'active': ?instance.active,
};
