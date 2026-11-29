// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_phase.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServicePhase _$ServicePhaseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ServicePhase', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['type', 'durationMinutes']);
      final val = ServicePhase(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$PhaseTypeEnumMap, v),
        ),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ServicePhaseToJson(ServicePhase instance) =>
    <String, dynamic>{
      'type': _$PhaseTypeEnumMap[instance.type]!,
      'durationMinutes': instance.durationMinutes,
    };

const _$PhaseTypeEnumMap = {PhaseType.WORK: 'WORK', PhaseType.WAIT: 'WAIT'};
