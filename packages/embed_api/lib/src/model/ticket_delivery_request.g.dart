// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_delivery_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TicketDeliveryRequest _$TicketDeliveryRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TicketDeliveryRequest', json, ($checkedConvert) {
  final val = TicketDeliveryRequest(
    email: $checkedConvert('email', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$TicketDeliveryRequestToJson(
  TicketDeliveryRequest instance,
) => <String, dynamic>{'email': ?instance.email};
