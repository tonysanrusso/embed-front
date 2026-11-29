// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_data_options.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BusinessDataOptions _$BusinessDataOptionsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BusinessDataOptions', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'clientTerms',
          'centerTypes',
          'taxRegimes',
          'taxIdDigitsOnly',
        ],
      );
      final val = BusinessDataOptions(
        clientTerms: $checkedConvert(
          'clientTerms',
          (v) => (v as List<dynamic>)
              .map((e) => ClientTermOption.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        centerTypes: $checkedConvert(
          'centerTypes',
          (v) => (v as List<dynamic>)
              .map((e) => CenterTypeOption.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        taxRegimes: $checkedConvert(
          'taxRegimes',
          (v) => (v as List<dynamic>)
              .map((e) => TaxRegimeOption.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        taxIdName: $checkedConvert('taxIdName', (v) => v as String?),
        taxIdDigitsOnly: $checkedConvert('taxIdDigitsOnly', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$BusinessDataOptionsToJson(
  BusinessDataOptions instance,
) => <String, dynamic>{
  'clientTerms': instance.clientTerms.map((e) => e.toJson()).toList(),
  'centerTypes': instance.centerTypes.map((e) => e.toJson()).toList(),
  'taxRegimes': instance.taxRegimes.map((e) => e.toJson()).toList(),
  'taxIdName': ?instance.taxIdName,
  'taxIdDigitsOnly': instance.taxIdDigitsOnly,
};
