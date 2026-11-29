// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_template_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageTemplateRequest _$MessageTemplateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MessageTemplateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['body']);
  final val = MessageTemplateRequest(
    subject: $checkedConvert('subject', (v) => v as String?),
    body: $checkedConvert('body', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$MessageTemplateRequestToJson(
  MessageTemplateRequest instance,
) => <String, dynamic>{'subject': ?instance.subject, 'body': instance.body};
