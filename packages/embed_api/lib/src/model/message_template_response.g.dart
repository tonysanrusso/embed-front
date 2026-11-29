// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_template_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageTemplateResponse _$MessageTemplateResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MessageTemplateResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['kind', 'channel', 'body', 'custom']);
  final val = MessageTemplateResponse(
    kind: $checkedConvert('kind', (v) => $enumDecode(_$MessageKindEnumMap, v)),
    channel: $checkedConvert(
      'channel',
      (v) => $enumDecode(_$MessageChannelEnumMap, v),
    ),
    subject: $checkedConvert('subject', (v) => v as String?),
    body: $checkedConvert('body', (v) => v as String),
    custom: $checkedConvert('custom', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$MessageTemplateResponseToJson(
  MessageTemplateResponse instance,
) => <String, dynamic>{
  'kind': _$MessageKindEnumMap[instance.kind]!,
  'channel': _$MessageChannelEnumMap[instance.channel]!,
  'subject': ?instance.subject,
  'body': instance.body,
  'custom': instance.custom,
};

const _$MessageKindEnumMap = {
  MessageKind.APPOINTMENT_REMINDER: 'APPOINTMENT_REMINDER',
  MessageKind.RESCHEDULE_NOTICE: 'RESCHEDULE_NOTICE',
  MessageKind.RECEIPT_DELIVERY: 'RECEIPT_DELIVERY',
  MessageKind.SIGNED_DOCUMENT: 'SIGNED_DOCUMENT',
};

const _$MessageChannelEnumMap = {
  MessageChannel.EMAIL: 'EMAIL',
  MessageChannel.WHATSAPP: 'WHATSAPP',
};
