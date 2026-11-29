// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_alert_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientAlertResponse _$ClientAlertResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientAlertResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'clientId', 'type', 'description', 'active'],
      );
      final val = ClientAlertResponse(
        id: $checkedConvert('id', (v) => v as String),
        clientId: $checkedConvert('clientId', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$ClientAlertTypeEnumMap, v),
        ),
        description: $checkedConvert('description', (v) => v as String),
        questionId: $checkedConvert('questionId', (v) => v as String?),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ClientAlertResponseToJson(
  ClientAlertResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'type': _$ClientAlertTypeEnumMap[instance.type]!,
  'description': instance.description,
  'questionId': ?instance.questionId,
  'active': instance.active,
};

const _$ClientAlertTypeEnumMap = {
  ClientAlertType.ALLERGY: 'ALLERGY',
  ClientAlertType.CONTRAINDICATION: 'CONTRAINDICATION',
  ClientAlertType.QUESTIONNAIRE: 'QUESTIONNAIRE',
};
