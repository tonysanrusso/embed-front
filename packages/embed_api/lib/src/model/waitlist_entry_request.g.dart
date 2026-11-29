// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_entry_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistEntryRequest _$WaitlistEntryRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WaitlistEntryRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'clientId',
      'serviceId',
      'preferredFrom',
      'preferredTo',
    ],
  );
  final val = WaitlistEntryRequest(
    clientId: $checkedConvert('clientId', (v) => v as String),
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    variantId: $checkedConvert('variantId', (v) => v as String?),
    professionalId: $checkedConvert('professionalId', (v) => v as String?),
    preferredFrom: $checkedConvert('preferredFrom', (v) => v as String),
    preferredTo: $checkedConvert('preferredTo', (v) => v as String),
    notes: $checkedConvert('notes', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$WaitlistEntryRequestToJson(
  WaitlistEntryRequest instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'serviceId': instance.serviceId,
  'variantId': ?instance.variantId,
  'professionalId': ?instance.professionalId,
  'preferredFrom': instance.preferredFrom,
  'preferredTo': instance.preferredTo,
  'notes': ?instance.notes,
};
