// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_whatsapp_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TicketWhatsappRequest _$TicketWhatsappRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TicketWhatsappRequest', json, ($checkedConvert) {
  final val = TicketWhatsappRequest(
    phone: $checkedConvert('phone', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$TicketWhatsappRequestToJson(
  TicketWhatsappRequest instance,
) => <String, dynamic>{'phone': ?instance.phone};
