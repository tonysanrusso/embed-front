// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentResponse _$AppointmentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'branchId',
      'origin',
      'visitStatus',
      'paymentStatus',
      'startsAt',
      'endsAt',
      'currency',
      'totalAmount',
      'depositRequired',
      'lateCancellationFrom',
      'lines',
    ],
  );
  final val = AppointmentResponse(
    id: $checkedConvert('id', (v) => v as String),
    branchId: $checkedConvert('branchId', (v) => v as String),
    client: $checkedConvert(
      'client',
      (v) => v == null
          ? null
          : AppointmentClient.fromJson(v as Map<String, dynamic>),
    ),
    origin: $checkedConvert(
      'origin',
      (v) => $enumDecode(_$AppointmentOriginEnumMap, v),
    ),
    visitStatus: $checkedConvert(
      'visitStatus',
      (v) => $enumDecode(_$VisitStatusEnumMap, v),
    ),
    paymentStatus: $checkedConvert(
      'paymentStatus',
      (v) => $enumDecode(_$AppointmentPaymentStatusEnumMap, v),
    ),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    currency: $checkedConvert('currency', (v) => v as String),
    totalAmount: $checkedConvert('totalAmount', (v) => v as num),
    depositRequired: $checkedConvert('depositRequired', (v) => v as num),
    depositDueAt: $checkedConvert(
      'depositDueAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    notes: $checkedConvert('notes', (v) => v as String?),
    cancellationReason: $checkedConvert(
      'cancellationReason',
      (v) => v as String?,
    ),
    cancellationCause: $checkedConvert(
      'cancellationCause',
      (v) => $enumDecodeNullable(_$AppointmentCancellationCauseEnumMap, v),
    ),
    lateCancellationFrom: $checkedConvert(
      'lateCancellationFrom',
      (v) => DateTime.parse(v as String),
    ),
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AppointmentLineResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    warnings: $checkedConvert(
      'warnings',
      (v) => (v as List<dynamic>?)
          ?.map((e) => AppointmentWarning.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AppointmentResponseToJson(
  AppointmentResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'branchId': instance.branchId,
  'client': ?instance.client?.toJson(),
  'origin': _$AppointmentOriginEnumMap[instance.origin]!,
  'visitStatus': _$VisitStatusEnumMap[instance.visitStatus]!,
  'paymentStatus': _$AppointmentPaymentStatusEnumMap[instance.paymentStatus]!,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'currency': instance.currency,
  'totalAmount': instance.totalAmount,
  'depositRequired': instance.depositRequired,
  'depositDueAt': ?instance.depositDueAt?.toIso8601String(),
  'notes': ?instance.notes,
  'cancellationReason': ?instance.cancellationReason,
  'cancellationCause':
      ?_$AppointmentCancellationCauseEnumMap[instance.cancellationCause],
  'lateCancellationFrom': instance.lateCancellationFrom.toIso8601String(),
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'warnings': ?instance.warnings?.map((e) => e.toJson()).toList(),
};

const _$AppointmentOriginEnumMap = {
  AppointmentOrigin.BOOKED: 'BOOKED',
  AppointmentOrigin.WALK_IN: 'WALK_IN',
};

const _$VisitStatusEnumMap = {
  VisitStatus.PENDING_DEPOSIT: 'PENDING_DEPOSIT',
  VisitStatus.BOOKED: 'BOOKED',
  VisitStatus.CONFIRMED: 'CONFIRMED',
  VisitStatus.ARRIVED: 'ARRIVED',
  VisitStatus.IN_PROGRESS: 'IN_PROGRESS',
  VisitStatus.COMPLETED: 'COMPLETED',
  VisitStatus.NOT_PERFORMED: 'NOT_PERFORMED',
  VisitStatus.CANCELLED_ON_TIME: 'CANCELLED_ON_TIME',
  VisitStatus.CANCELLED_LATE: 'CANCELLED_LATE',
  VisitStatus.NO_SHOW: 'NO_SHOW',
};

const _$AppointmentPaymentStatusEnumMap = {
  AppointmentPaymentStatus.UNPAID: 'UNPAID',
  AppointmentPaymentStatus.DEPOSIT_PAID: 'DEPOSIT_PAID',
  AppointmentPaymentStatus.PAID: 'PAID',
};

const _$AppointmentCancellationCauseEnumMap = {
  AppointmentCancellationCause.CLIENT: 'CLIENT',
  AppointmentCancellationCause.CENTER: 'CENTER',
};
