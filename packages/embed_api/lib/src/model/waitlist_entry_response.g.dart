// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_entry_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistEntryResponse _$WaitlistEntryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WaitlistEntryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'client',
      'serviceId',
      'preferredFrom',
      'preferredTo',
      'status',
    ],
  );
  final val = WaitlistEntryResponse(
    id: $checkedConvert('id', (v) => v as String),
    client: $checkedConvert(
      'client',
      (v) => AppointmentClient.fromJson(v as Map<String, dynamic>),
    ),
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    variantId: $checkedConvert('variantId', (v) => v as String?),
    professionalId: $checkedConvert('professionalId', (v) => v as String?),
    preferredFrom: $checkedConvert('preferredFrom', (v) => v as String),
    preferredTo: $checkedConvert('preferredTo', (v) => v as String),
    notes: $checkedConvert('notes', (v) => v as String?),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$WaitlistStatusEnumMap, v),
    ),
    bookedAppointmentId: $checkedConvert(
      'bookedAppointmentId',
      (v) => v as String?,
    ),
  );
  return val;
});

Map<String, dynamic> _$WaitlistEntryResponseToJson(
  WaitlistEntryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'client': instance.client.toJson(),
  'serviceId': instance.serviceId,
  'variantId': ?instance.variantId,
  'professionalId': ?instance.professionalId,
  'preferredFrom': instance.preferredFrom,
  'preferredTo': instance.preferredTo,
  'notes': ?instance.notes,
  'status': _$WaitlistStatusEnumMap[instance.status]!,
  'bookedAppointmentId': ?instance.bookedAppointmentId,
};

const _$WaitlistStatusEnumMap = {
  WaitlistStatus.WAITING: 'WAITING',
  WaitlistStatus.BOOKED: 'BOOKED',
  WaitlistStatus.CANCELLED: 'CANCELLED',
};
