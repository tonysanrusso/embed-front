// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_term_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientTermRequest _$ClientTermRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientTermRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['singular', 'plural', 'feminine']);
      final val = ClientTermRequest(
        singular: $checkedConvert('singular', (v) => v as String),
        plural: $checkedConvert('plural', (v) => v as String),
        feminine: $checkedConvert('feminine', (v) => v as bool),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num?)?.toInt()),
        active: $checkedConvert('active', (v) => v as bool? ?? true),
      );
      return val;
    });

Map<String, dynamic> _$ClientTermRequestToJson(ClientTermRequest instance) =>
    <String, dynamic>{
      'singular': instance.singular,
      'plural': instance.plural,
      'feminine': instance.feminine,
      'sortOrder': ?instance.sortOrder,
      'active': ?instance.active,
    };
