// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reschedule_notice_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RescheduleNoticeResponse _$RescheduleNoticeResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RescheduleNoticeResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['body', 'whatsappUrl']);
  final val = RescheduleNoticeResponse(
    body: $checkedConvert('body', (v) => v as String),
    whatsappUrl: $checkedConvert('whatsappUrl', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$RescheduleNoticeResponseToJson(
  RescheduleNoticeResponse instance,
) => <String, dynamic>{
  'body': instance.body,
  'whatsappUrl': instance.whatsappUrl,
};
