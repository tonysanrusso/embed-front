// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_review_item_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DayReviewItemResponse _$DayReviewItemResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DayReviewItemResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'appointmentId',
      'startsAt',
      'clientId',
      'clientName',
      'phone',
      'services',
      'pending',
    ],
  );
  final val = DayReviewItemResponse(
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    clientId: $checkedConvert('clientId', (v) => v as String),
    clientName: $checkedConvert('clientName', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String),
    services: $checkedConvert(
      'services',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    pending: $checkedConvert(
      'pending',
      (v) => (v as List<dynamic>)
          .map((e) => $enumDecode(_$DayReviewPendingEnumMap, e))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$DayReviewItemResponseToJson(
  DayReviewItemResponse instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'startsAt': instance.startsAt.toIso8601String(),
  'clientId': instance.clientId,
  'clientName': instance.clientName,
  'phone': instance.phone,
  'services': instance.services,
  'pending': instance.pending
      .map((e) => _$DayReviewPendingEnumMap[e]!)
      .toList(),
};

const _$DayReviewPendingEnumMap = {
  DayReviewPending.INCOMPLETE_RECORD: 'INCOMPLETE_RECORD',
  DayReviewPending.UNPAID_DEPOSIT: 'UNPAID_DEPOSIT',
  DayReviewPending.NEW_CLIENT: 'NEW_CLIENT',
  DayReviewPending.UNCONFIRMED: 'UNCONFIRMED',
};
