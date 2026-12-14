// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_line_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentLineResponse _$AppointmentLineResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentLineResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'serviceId',
      'professionalId',
      'equipmentIds',
      'plannedStart',
      'plannedEnd',
      'cleanupMinutes',
      'price',
      'priceSource',
      'depositAmount',
      'status',
      'phases',
      'requiresConsent',
    ],
  );
  final val = AppointmentLineResponse(
    id: $checkedConvert('id', (v) => v as String),
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    variantId: $checkedConvert('variantId', (v) => v as String?),
    variantName: $checkedConvert('variantName', (v) => v as String?),
    professionalId: $checkedConvert('professionalId', (v) => v as String),
    roomId: $checkedConvert('roomId', (v) => v as String?),
    roomName: $checkedConvert('roomName', (v) => v as String?),
    equipmentIds: $checkedConvert(
      'equipmentIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    plannedStart: $checkedConvert(
      'plannedStart',
      (v) => DateTime.parse(v as String),
    ),
    plannedEnd: $checkedConvert(
      'plannedEnd',
      (v) => DateTime.parse(v as String),
    ),
    cleanupMinutes: $checkedConvert(
      'cleanupMinutes',
      (v) => (v as num).toInt(),
    ),
    price: $checkedConvert('price', (v) => v as num),
    priceSource: $checkedConvert(
      'priceSource',
      (v) => $enumDecode(_$PriceSourceEnumMap, v),
    ),
    depositAmount: $checkedConvert('depositAmount', (v) => v as num),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$AppointmentLineStatusEnumMap, v),
    ),
    actualStart: $checkedConvert(
      'actualStart',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    actualEnd: $checkedConvert(
      'actualEnd',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    notPerformedReason: $checkedConvert(
      'notPerformedReason',
      (v) => v as String?,
    ),
    phases: $checkedConvert(
      'phases',
      (v) => (v as List<dynamic>)
          .map((e) => AppointmentPhase.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    requiresConsent: $checkedConvert('requiresConsent', (v) => v as bool),
    consentCover: $checkedConvert(
      'consentCover',
      (v) =>
          v == null ? null : ConsentCover.fromJson(v as Map<String, dynamic>),
    ),
    unbooked: $checkedConvert('unbooked', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$AppointmentLineResponseToJson(
  AppointmentLineResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'serviceId': instance.serviceId,
  'variantId': ?instance.variantId,
  'variantName': ?instance.variantName,
  'professionalId': instance.professionalId,
  'roomId': ?instance.roomId,
  'roomName': ?instance.roomName,
  'equipmentIds': instance.equipmentIds,
  'plannedStart': instance.plannedStart.toIso8601String(),
  'plannedEnd': instance.plannedEnd.toIso8601String(),
  'cleanupMinutes': instance.cleanupMinutes,
  'price': instance.price,
  'priceSource': _$PriceSourceEnumMap[instance.priceSource]!,
  'depositAmount': instance.depositAmount,
  'status': _$AppointmentLineStatusEnumMap[instance.status]!,
  'actualStart': ?instance.actualStart?.toIso8601String(),
  'actualEnd': ?instance.actualEnd?.toIso8601String(),
  'notPerformedReason': ?instance.notPerformedReason,
  'phases': instance.phases.map((e) => e.toJson()).toList(),
  'requiresConsent': instance.requiresConsent,
  'consentCover': ?instance.consentCover?.toJson(),
  'unbooked': ?instance.unbooked,
};

const _$PriceSourceEnumMap = {
  PriceSource.PROFESSIONAL: 'PROFESSIONAL',
  PriceSource.LEVEL: 'LEVEL',
  PriceSource.BASE: 'BASE',
};

const _$AppointmentLineStatusEnumMap = {
  AppointmentLineStatus.PENDING: 'PENDING',
  AppointmentLineStatus.IN_PROGRESS: 'IN_PROGRESS',
  AppointmentLineStatus.COMPLETED: 'COMPLETED',
  AppointmentLineStatus.NOT_PERFORMED: 'NOT_PERFORMED',
};
