// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_term_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientTermResponse _$ClientTermResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientTermResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'code',
          'singular',
          'plural',
          'feminine',
          'sortOrder',
          'active',
        ],
      );
      final val = ClientTermResponse(
        code: $checkedConvert('code', (v) => v as String),
        singular: $checkedConvert('singular', (v) => v as String),
        plural: $checkedConvert('plural', (v) => v as String),
        feminine: $checkedConvert('feminine', (v) => v as bool),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ClientTermResponseToJson(ClientTermResponse instance) =>
    <String, dynamic>{
      'code': instance.code,
      'singular': instance.singular,
      'plural': instance.plural,
      'feminine': instance.feminine,
      'sortOrder': instance.sortOrder,
      'active': instance.active,
    };
