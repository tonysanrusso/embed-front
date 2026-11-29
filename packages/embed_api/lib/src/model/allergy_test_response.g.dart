// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allergy_test_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AllergyTestResponse _$AllergyTestResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AllergyTestResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'clientId', 'testedOn', 'result'],
      );
      final val = AllergyTestResponse(
        id: $checkedConvert('id', (v) => v as String),
        clientId: $checkedConvert('clientId', (v) => v as String),
        testedOn: $checkedConvert('testedOn', (v) => v as String),
        substance: $checkedConvert('substance', (v) => v as String?),
        result: $checkedConvert('result', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AllergyTestResponseToJson(
  AllergyTestResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'testedOn': instance.testedOn,
  'substance': ?instance.substance,
  'result': instance.result,
};
