// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_alert_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientAlertRequest _$ClientAlertRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientAlertRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['type', 'description']);
      final val = ClientAlertRequest(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$ClientAlertTypeEnumMap, v),
        ),
        description: $checkedConvert('description', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ClientAlertRequestToJson(ClientAlertRequest instance) =>
    <String, dynamic>{
      'type': _$ClientAlertTypeEnumMap[instance.type]!,
      'description': instance.description,
    };

const _$ClientAlertTypeEnumMap = {
  ClientAlertType.ALLERGY: 'ALLERGY',
  ClientAlertType.CONTRAINDICATION: 'CONTRAINDICATION',
  ClientAlertType.QUESTIONNAIRE: 'QUESTIONNAIRE',
};
