// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryUpdateRequest _$CategoryUpdateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CategoryUpdateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name']);
  final val = CategoryUpdateRequest(
    name: $checkedConvert('name', (v) => v as String),
    sortOrder: $checkedConvert('sortOrder', (v) => (v as num?)?.toInt() ?? 0),
    active: $checkedConvert('active', (v) => v as bool? ?? true),
  );
  return val;
});

Map<String, dynamic> _$CategoryUpdateRequestToJson(
  CategoryUpdateRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'sortOrder': ?instance.sortOrder,
  'active': ?instance.active,
};
