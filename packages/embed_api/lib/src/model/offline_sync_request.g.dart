// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_sync_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfflineSyncRequest _$OfflineSyncRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OfflineSyncRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['actions']);
      final val = OfflineSyncRequest(
        actions: $checkedConvert(
          'actions',
          (v) => (v as List<dynamic>)
              .map(
                (e) => OfflineActionRequest.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OfflineSyncRequestToJson(OfflineSyncRequest instance) =>
    <String, dynamic>{
      'actions': instance.actions.map((e) => e.toJson()).toList(),
    };
