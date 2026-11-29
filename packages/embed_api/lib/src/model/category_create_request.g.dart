// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryCreateRequest _$CategoryCreateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CategoryCreateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['kind', 'name']);
  final val = CategoryCreateRequest(
    kind: $checkedConvert('kind', (v) => $enumDecode(_$CategoryKindEnumMap, v)),
    name: $checkedConvert('name', (v) => v as String),
    sortOrder: $checkedConvert('sortOrder', (v) => (v as num?)?.toInt() ?? 0),
    active: $checkedConvert('active', (v) => v as bool? ?? true),
  );
  return val;
});

Map<String, dynamic> _$CategoryCreateRequestToJson(
  CategoryCreateRequest instance,
) => <String, dynamic>{
  'kind': _$CategoryKindEnumMap[instance.kind]!,
  'name': instance.name,
  'sortOrder': ?instance.sortOrder,
  'active': ?instance.active,
};

const _$CategoryKindEnumMap = {
  CategoryKind.SERVICE: 'SERVICE',
  CategoryKind.PRODUCT: 'PRODUCT',
};
