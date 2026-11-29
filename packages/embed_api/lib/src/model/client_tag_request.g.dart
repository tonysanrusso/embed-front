// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_tag_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientTagRequest _$ClientTagRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientTagRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = ClientTagRequest(
        name: $checkedConvert('name', (v) => v as String),
        color: $checkedConvert('color', (v) => v as String?),
        active: $checkedConvert('active', (v) => v as bool? ?? true),
      );
      return val;
    });

Map<String, dynamic> _$ClientTagRequestToJson(ClientTagRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'color': ?instance.color,
      'active': ?instance.active,
    };
