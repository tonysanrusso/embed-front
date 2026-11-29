// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_warning.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentWarning _$AppointmentWarningFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppointmentWarning', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'lineId', 'message']);
      final val = AppointmentWarning(
        code: $checkedConvert(
          'code',
          (v) => $enumDecode(_$AppointmentWarningCodeEnumMap, v),
        ),
        lineId: $checkedConvert('lineId', (v) => v as String),
        message: $checkedConvert('message', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AppointmentWarningToJson(AppointmentWarning instance) =>
    <String, dynamic>{
      'code': _$AppointmentWarningCodeEnumMap[instance.code]!,
      'lineId': instance.lineId,
      'message': instance.message,
    };

const _$AppointmentWarningCodeEnumMap = {
  AppointmentWarningCode.MIN_INTERVAL: 'MIN_INTERVAL',
};
