// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tax_regime_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaxRegimeOption _$TaxRegimeOptionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TaxRegimeOption', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'name']);
      final val = TaxRegimeOption(
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$TaxRegimeOptionToJson(TaxRegimeOption instance) =>
    <String, dynamic>{'code': instance.code, 'name': instance.name};
