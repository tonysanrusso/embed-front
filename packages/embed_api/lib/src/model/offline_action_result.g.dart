// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_action_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfflineActionResult _$OfflineActionResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OfflineActionResult', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'status']);
      final val = OfflineActionResult(
        id: $checkedConvert('id', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$OfflineActionResultStatusEnumEnumMap, v),
        ),
        errorCode: $checkedConvert('errorCode', (v) => v as String?),
        errorMessage: $checkedConvert('errorMessage', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$OfflineActionResultToJson(
  OfflineActionResult instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': _$OfflineActionResultStatusEnumEnumMap[instance.status]!,
  'errorCode': ?instance.errorCode,
  'errorMessage': ?instance.errorMessage,
};

const _$OfflineActionResultStatusEnumEnumMap = {
  OfflineActionResultStatusEnum.APPLIED: 'APPLIED',
  OfflineActionResultStatusEnum.REJECTED: 'REJECTED',
};
