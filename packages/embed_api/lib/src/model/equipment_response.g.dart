// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equipment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EquipmentResponse _$EquipmentResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EquipmentResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'branchId', 'name', 'sortOrder', 'active'],
      );
      final val = EquipmentResponse(
        id: $checkedConvert('id', (v) => v as String),
        branchId: $checkedConvert('branchId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$EquipmentResponseToJson(EquipmentResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'branchId': instance.branchId,
      'name': instance.name,
      'sortOrder': instance.sortOrder,
      'active': instance.active,
    };
