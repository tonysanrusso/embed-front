// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_tag_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientTagResponse _$ClientTagResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientTagResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'active']);
      final val = ClientTagResponse(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        color: $checkedConvert('color', (v) => v as String?),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ClientTagResponseToJson(ClientTagResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'color': ?instance.color,
      'active': instance.active,
    };
