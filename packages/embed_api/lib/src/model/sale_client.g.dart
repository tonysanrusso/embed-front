// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleClient _$SaleClientFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleClient', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id']);
      final val = SaleClient(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SaleClientToJson(SaleClient instance) =>
    <String, dynamic>{'id': instance.id, 'fullName': ?instance.fullName};
