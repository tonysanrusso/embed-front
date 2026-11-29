// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equipment_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EquipmentRequest _$EquipmentRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EquipmentRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = EquipmentRequest(
        name: $checkedConvert('name', (v) => v as String),
        sortOrder: $checkedConvert(
          'sortOrder',
          (v) => (v as num?)?.toInt() ?? 0,
        ),
        active: $checkedConvert('active', (v) => v as bool? ?? true),
      );
      return val;
    });

Map<String, dynamic> _$EquipmentRequestToJson(EquipmentRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'sortOrder': ?instance.sortOrder,
      'active': ?instance.active,
    };
