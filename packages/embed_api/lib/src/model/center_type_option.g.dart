// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_type_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterTypeOption _$CenterTypeOptionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterTypeOption', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'name']);
      final val = CenterTypeOption(
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CenterTypeOptionToJson(CenterTypeOption instance) =>
    <String, dynamic>{'code': instance.code, 'name': instance.name};
