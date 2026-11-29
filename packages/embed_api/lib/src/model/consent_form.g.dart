// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_form.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConsentForm _$ConsentFormFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ConsentForm', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['lineId', 'serviceName', 'title', 'text'],
      );
      final val = ConsentForm(
        lineId: $checkedConvert('lineId', (v) => v as String),
        serviceName: $checkedConvert('serviceName', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        text: $checkedConvert('text', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ConsentFormToJson(ConsentForm instance) =>
    <String, dynamic>{
      'lineId': instance.lineId,
      'serviceName': instance.serviceName,
      'title': instance.title,
      'text': instance.text,
    };
