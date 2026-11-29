// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'country_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CountryResponse _$CountryResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CountryResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'name', 'currency']);
      final val = CountryResponse(
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        currency: $checkedConvert('currency', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CountryResponseToJson(CountryResponse instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
      'currency': instance.currency,
    };
