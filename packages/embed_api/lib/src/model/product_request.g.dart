// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductRequest _$ProductRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['categoryId', 'name', 'price']);
      final val = ProductRequest(
        categoryId: $checkedConvert('categoryId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        price: $checkedConvert('price', (v) => v as num),
        taxTypeId: $checkedConvert('taxTypeId', (v) => v as String?),
        sortOrder: $checkedConvert(
          'sortOrder',
          (v) => (v as num?)?.toInt() ?? 0,
        ),
        active: $checkedConvert('active', (v) => v as bool? ?? true),
      );
      return val;
    });

Map<String, dynamic> _$ProductRequestToJson(ProductRequest instance) =>
    <String, dynamic>{
      'categoryId': instance.categoryId,
      'name': instance.name,
      'price': instance.price,
      'taxTypeId': ?instance.taxTypeId,
      'sortOrder': ?instance.sortOrder,
      'active': ?instance.active,
    };
