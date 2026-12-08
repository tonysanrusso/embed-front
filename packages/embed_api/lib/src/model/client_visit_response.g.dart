// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_visit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientVisitResponse _$ClientVisitResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientVisitResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'appointmentId',
      'startsAt',
      'endsAt',
      'status',
      'totalAmount',
      'currency',
      'services',
    ],
  );
  final val = ClientVisitResponse(
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$ClientVisitStatusEnumMap, v),
    ),
    totalAmount: $checkedConvert('totalAmount', (v) => v as num),
    currency: $checkedConvert('currency', (v) => v as String),
    services: $checkedConvert(
      'services',
      (v) => (v as List<dynamic>)
          .map((e) => ClientVisitService.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    cancellationCause: $checkedConvert(
      'cancellationCause',
      (v) => $enumDecodeNullable(_$AppointmentCancellationCauseEnumMap, v),
    ),
    cancellationReason: $checkedConvert(
      'cancellationReason',
      (v) => v as String?,
    ),
    closedByName: $checkedConvert('closedByName', (v) => v as String?),
    closedAt: $checkedConvert(
      'closedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientVisitResponseToJson(
  ClientVisitResponse instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'status': _$ClientVisitStatusEnumMap[instance.status]!,
  'totalAmount': instance.totalAmount,
  'currency': instance.currency,
  'services': instance.services.map((e) => e.toJson()).toList(),
  'cancellationCause':
      ?_$AppointmentCancellationCauseEnumMap[instance.cancellationCause],
  'cancellationReason': ?instance.cancellationReason,
  'closedByName': ?instance.closedByName,
  'closedAt': ?instance.closedAt?.toIso8601String(),
};

const _$ClientVisitStatusEnumMap = {
  ClientVisitStatus.PENDING_DEPOSIT: 'PENDING_DEPOSIT',
  ClientVisitStatus.BOOKED: 'BOOKED',
  ClientVisitStatus.CONFIRMED: 'CONFIRMED',
  ClientVisitStatus.ARRIVED: 'ARRIVED',
  ClientVisitStatus.IN_PROGRESS: 'IN_PROGRESS',
  ClientVisitStatus.COMPLETED: 'COMPLETED',
  ClientVisitStatus.NOT_PERFORMED: 'NOT_PERFORMED',
  ClientVisitStatus.CANCELLED_ON_TIME: 'CANCELLED_ON_TIME',
  ClientVisitStatus.CANCELLED_LATE: 'CANCELLED_LATE',
  ClientVisitStatus.NO_SHOW: 'NO_SHOW',
};

const _$AppointmentCancellationCauseEnumMap = {
  AppointmentCancellationCause.CLIENT: 'CLIENT',
  AppointmentCancellationCause.CENTER: 'CENTER',
};
