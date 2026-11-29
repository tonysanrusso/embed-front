// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductResponse _$ProductResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'categoryId',
          'name',
          'price',
          'currency',
          'taxTypeId',
          'sortOrder',
          'active',
        ],
      );
      final val = ProductResponse(
        id: $checkedConvert('id', (v) => v as String),
        categoryId: $checkedConvert('categoryId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        price: $checkedConvert('price', (v) => v as num),
        currency: $checkedConvert('currency', (v) => v as String),
        taxTypeId: $checkedConvert('taxTypeId', (v) => v as String),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ProductResponseToJson(ProductResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'categoryId': instance.categoryId,
      'name': instance.name,
      'price': instance.price,
      'currency': instance.currency,
      'taxTypeId': instance.taxTypeId,
      'sortOrder': instance.sortOrder,
      'active': instance.active,
    };
