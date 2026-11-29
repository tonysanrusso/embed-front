// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchResponse _$BranchResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BranchResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'name', 'timezone', 'active'],
      );
      final val = BranchResponse(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        address: $checkedConvert('address', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String?),
        whatsapp: $checkedConvert('whatsapp', (v) => v as String?),
        timezone: $checkedConvert('timezone', (v) => v as String),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$BranchResponseToJson(BranchResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': ?instance.address,
      'phone': ?instance.phone,
      'whatsapp': ?instance.whatsapp,
      'timezone': instance.timezone,
      'active': instance.active,
    };
