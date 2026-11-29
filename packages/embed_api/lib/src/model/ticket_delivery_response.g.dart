// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_delivery_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TicketDeliveryResponse _$TicketDeliveryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TicketDeliveryResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['recipient', 'sent']);
  final val = TicketDeliveryResponse(
    recipient: $checkedConvert('recipient', (v) => v as String),
    sent: $checkedConvert('sent', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$TicketDeliveryResponseToJson(
  TicketDeliveryResponse instance,
) => <String, dynamic>{'recipient': instance.recipient, 'sent': instance.sent};
