// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_visit_service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientVisitService _$ClientVisitServiceFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientVisitService', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['lineId', 'name', 'professionalName', 'performed'],
  );
  final val = ClientVisitService(
    lineId: $checkedConvert('lineId', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    professionalName: $checkedConvert('professionalName', (v) => v as String),
    performed: $checkedConvert('performed', (v) => v as bool),
    notPerformedReason: $checkedConvert(
      'notPerformedReason',
      (v) => v as String?,
    ),
    consentCover: $checkedConvert(
      'consentCover',
      (v) =>
          v == null ? null : ConsentCover.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientVisitServiceToJson(ClientVisitService instance) =>
    <String, dynamic>{
      'lineId': instance.lineId,
      'name': instance.name,
      'professionalName': instance.professionalName,
      'performed': instance.performed,
      'notPerformedReason': ?instance.notPerformedReason,
      'consentCover': ?instance.consentCover?.toJson(),
    };
