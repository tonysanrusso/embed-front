// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentClient _$AppointmentClientFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppointmentClient', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'tags']);
      final val = AppointmentClient(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String?),
        tags: $checkedConvert(
          'tags',
          (v) => (v as List<dynamic>)
              .map((e) => ClientTagResponse.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AppointmentClientToJson(AppointmentClient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': ?instance.fullName,
      'phone': ?instance.phone,
      'tags': instance.tags.map((e) => e.toJson()).toList(),
    };
