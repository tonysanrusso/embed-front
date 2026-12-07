// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handover_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HandoverRequest _$HandoverRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HandoverRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['fromEmployeeId', 'toEmployeeId']);
      final val = HandoverRequest(
        fromEmployeeId: $checkedConvert('fromEmployeeId', (v) => v as String),
        toEmployeeId: $checkedConvert('toEmployeeId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$HandoverRequestToJson(HandoverRequest instance) =>
    <String, dynamic>{
      'fromEmployeeId': instance.fromEmployeeId,
      'toEmployeeId': instance.toEmployeeId,
    };
