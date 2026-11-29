// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_sync_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfflineSyncResponse _$OfflineSyncResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OfflineSyncResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['results']);
      final val = OfflineSyncResponse(
        results: $checkedConvert(
          'results',
          (v) => (v as List<dynamic>)
              .map(
                (e) => OfflineActionResult.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OfflineSyncResponseToJson(
  OfflineSyncResponse instance,
) => <String, dynamic>{
  'results': instance.results.map((e) => e.toJson()).toList(),
};
