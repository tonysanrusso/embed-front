// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handover_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HandoverSummaryResponse _$HandoverSummaryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('HandoverSummaryResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['appointments']);
  final val = HandoverSummaryResponse(
    appointments: $checkedConvert('appointments', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$HandoverSummaryResponseToJson(
  HandoverSummaryResponse instance,
) => <String, dynamic>{'appointments': instance.appointments};
