// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BusinessData _$BusinessDataFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BusinessData', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['tradeName']);
      final val = BusinessData(
        tradeName: $checkedConvert('tradeName', (v) => v as String),
        legalName: $checkedConvert('legalName', (v) => v as String?),
        taxId: $checkedConvert('taxId', (v) => v as String?),
        taxRegimeCode: $checkedConvert('taxRegimeCode', (v) => v as String?),
        clientTerm: $checkedConvert('clientTerm', (v) => v as String?),
        centerTypes: $checkedConvert(
          'centerTypes',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toSet(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BusinessDataToJson(BusinessData instance) =>
    <String, dynamic>{
      'tradeName': instance.tradeName,
      'legalName': ?instance.legalName,
      'taxId': ?instance.taxId,
      'taxRegimeCode': ?instance.taxRegimeCode,
      'clientTerm': ?instance.clientTerm,
      'centerTypes': ?instance.centerTypes?.toList(),
    };
