// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryResponse _$CategoryResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CategoryResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'kind', 'name', 'sortOrder', 'active'],
      );
      final val = CategoryResponse(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$CategoryKindEnumMap, v),
        ),
        name: $checkedConvert('name', (v) => v as String),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CategoryResponseToJson(CategoryResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$CategoryKindEnumMap[instance.kind]!,
      'name': instance.name,
      'sortOrder': instance.sortOrder,
      'active': instance.active,
    };

const _$CategoryKindEnumMap = {
  CategoryKind.SERVICE: 'SERVICE',
  CategoryKind.PRODUCT: 'PRODUCT',
};
