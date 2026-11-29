// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_phase.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentPhase _$AppointmentPhaseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentPhase', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type', 'startsAt', 'endsAt']);
  final val = AppointmentPhase(
    type: $checkedConvert('type', (v) => $enumDecode(_$PhaseTypeEnumMap, v)),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$AppointmentPhaseToJson(AppointmentPhase instance) =>
    <String, dynamic>{
      'type': _$PhaseTypeEnumMap[instance.type]!,
      'startsAt': instance.startsAt.toIso8601String(),
      'endsAt': instance.endsAt.toIso8601String(),
    };

const _$PhaseTypeEnumMap = {PhaseType.WORK: 'WORK', PhaseType.WAIT: 'WAIT'};
