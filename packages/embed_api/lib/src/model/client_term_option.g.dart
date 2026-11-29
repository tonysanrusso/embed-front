// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_term_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientTermOption _$ClientTermOptionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientTermOption', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['code', 'singular', 'plural', 'feminine'],
      );
      final val = ClientTermOption(
        code: $checkedConvert('code', (v) => v as String),
        singular: $checkedConvert('singular', (v) => v as String),
        plural: $checkedConvert('plural', (v) => v as String),
        feminine: $checkedConvert('feminine', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ClientTermOptionToJson(ClientTermOption instance) =>
    <String, dynamic>{
      'code': instance.code,
      'singular': instance.singular,
      'plural': instance.plural,
      'feminine': instance.feminine,
    };
