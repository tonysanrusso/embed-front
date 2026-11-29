// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_template_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseTemplateUpdateRequest _$BaseTemplateUpdateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BaseTemplateUpdateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'active']);
  final val = BaseTemplateUpdateRequest(
    name: $checkedConvert('name', (v) => v as String),
    active: $checkedConvert('active', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BaseTemplateUpdateRequestToJson(
  BaseTemplateUpdateRequest instance,
) => <String, dynamic>{'name': instance.name, 'active': instance.active};
