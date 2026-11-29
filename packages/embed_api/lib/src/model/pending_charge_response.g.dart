// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_charge_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingChargeResponse _$PendingChargeResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PendingChargeResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'appointmentId',
      'startsAt',
      'total',
      'depositPaid',
      'allFinished',
    ],
  );
  final val = PendingChargeResponse(
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    clientId: $checkedConvert('clientId', (v) => v as String?),
    clientName: $checkedConvert('clientName', (v) => v as String?),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    total: $checkedConvert('total', (v) => v as num),
    depositPaid: $checkedConvert('depositPaid', (v) => v as num),
    allFinished: $checkedConvert('allFinished', (v) => v as bool),
    openSaleId: $checkedConvert('openSaleId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PendingChargeResponseToJson(
  PendingChargeResponse instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'clientId': ?instance.clientId,
  'clientName': ?instance.clientName,
  'startsAt': instance.startsAt.toIso8601String(),
  'total': instance.total,
  'depositPaid': instance.depositPaid,
  'allFinished': instance.allFinished,
  'openSaleId': ?instance.openSaleId,
};
