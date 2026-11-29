// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_visits_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientVisitsResponse _$ClientVisitsResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientVisitsResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['upcoming', 'history', 'historyTotal', 'completed'],
  );
  final val = ClientVisitsResponse(
    upcoming: $checkedConvert(
      'upcoming',
      (v) => (v as List<dynamic>)
          .map((e) => ClientVisitResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    history: $checkedConvert(
      'history',
      (v) => (v as List<dynamic>)
          .map((e) => ClientVisitResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    historyTotal: $checkedConvert('historyTotal', (v) => (v as num).toInt()),
    completed: $checkedConvert('completed', (v) => (v as num).toInt()),
    lastCompletedAt: $checkedConvert(
      'lastCompletedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientVisitsResponseToJson(
  ClientVisitsResponse instance,
) => <String, dynamic>{
  'upcoming': instance.upcoming.map((e) => e.toJson()).toList(),
  'history': instance.history.map((e) => e.toJson()).toList(),
  'historyTotal': instance.historyTotal,
  'completed': instance.completed,
  'lastCompletedAt': ?instance.lastCompletedAt?.toIso8601String(),
};
