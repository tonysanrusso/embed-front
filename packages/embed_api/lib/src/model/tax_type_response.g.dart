// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tax_type_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaxTypeResponse _$TaxTypeResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TaxTypeResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'rate', 'preferred']);
      final val = TaxTypeResponse(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        rate: $checkedConvert('rate', (v) => v as num),
        preferred: $checkedConvert('preferred', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$TaxTypeResponseToJson(TaxTypeResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'rate': instance.rate,
      'preferred': instance.preferred,
    };
