// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_whatsapp_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TicketWhatsappResponse _$TicketWhatsappResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TicketWhatsappResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['body', 'whatsappUrl']);
  final val = TicketWhatsappResponse(
    body: $checkedConvert('body', (v) => v as String),
    whatsappUrl: $checkedConvert('whatsappUrl', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$TicketWhatsappResponseToJson(
  TicketWhatsappResponse instance,
) => <String, dynamic>{
  'body': instance.body,
  'whatsappUrl': instance.whatsappUrl,
};
