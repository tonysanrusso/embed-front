// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allergy_test_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AllergyTestRequest _$AllergyTestRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AllergyTestRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['testedOn', 'result']);
      final val = AllergyTestRequest(
        testedOn: $checkedConvert('testedOn', (v) => v as String),
        substance: $checkedConvert('substance', (v) => v as String?),
        result: $checkedConvert('result', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AllergyTestRequestToJson(AllergyTestRequest instance) =>
    <String, dynamic>{
      'testedOn': instance.testedOn,
      'substance': ?instance.substance,
      'result': instance.result,
    };
