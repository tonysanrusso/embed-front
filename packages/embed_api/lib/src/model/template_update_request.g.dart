// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateUpdateRequest _$TemplateUpdateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplateUpdateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name']);
  final val = TemplateUpdateRequest(
    name: $checkedConvert('name', (v) => v as String),
    active: $checkedConvert('active', (v) => v as bool? ?? true),
  );
  return val;
});

Map<String, dynamic> _$TemplateUpdateRequestToJson(
  TemplateUpdateRequest instance,
) => <String, dynamic>{'name': instance.name, 'active': ?instance.active};
