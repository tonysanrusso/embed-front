// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_visit_service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientVisitService _$ClientVisitServiceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientVisitService', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['name', 'professionalName', 'performed'],
      );
      final val = ClientVisitService(
        name: $checkedConvert('name', (v) => v as String),
        professionalName: $checkedConvert(
          'professionalName',
          (v) => v as String,
        ),
        performed: $checkedConvert('performed', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ClientVisitServiceToJson(ClientVisitService instance) =>
    <String, dynamic>{
      'name': instance.name,
      'professionalName': instance.professionalName,
      'performed': instance.performed,
    };
