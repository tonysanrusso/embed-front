// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flow_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FlowLine _$FlowLineFromJson(Map<String, dynamic> json) =>
    $checkedCreate('FlowLine', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'lineId',
          'consentSigned',
          'questionnaireMissing',
          'readyToStart',
        ],
      );
      final val = FlowLine(
        lineId: $checkedConvert('lineId', (v) => v as String),
        consentSigned: $checkedConvert('consentSigned', (v) => v as bool),
        questionnaireMissing: $checkedConvert(
          'questionnaireMissing',
          (v) => v as bool,
        ),
        readyToStart: $checkedConvert('readyToStart', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$FlowLineToJson(FlowLine instance) => <String, dynamic>{
  'lineId': instance.lineId,
  'consentSigned': instance.consentSigned,
  'questionnaireMissing': instance.questionnaireMissing,
  'readyToStart': instance.readyToStart,
};
