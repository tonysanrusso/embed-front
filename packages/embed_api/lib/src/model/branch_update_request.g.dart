// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchUpdateRequest _$BranchUpdateRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BranchUpdateRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'timezone']);
      final val = BranchUpdateRequest(
        name: $checkedConvert('name', (v) => v as String),
        address: $checkedConvert('address', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String?),
        whatsapp: $checkedConvert('whatsapp', (v) => v as String?),
        timezone: $checkedConvert('timezone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$BranchUpdateRequestToJson(
  BranchUpdateRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'address': ?instance.address,
  'phone': ?instance.phone,
  'whatsapp': ?instance.whatsapp,
  'timezone': instance.timezone,
};
