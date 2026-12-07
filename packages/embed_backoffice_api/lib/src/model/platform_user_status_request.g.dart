// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_user_status_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformUserStatusRequest _$PlatformUserStatusRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PlatformUserStatusRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['active']);
  final val = PlatformUserStatusRequest(
    active: $checkedConvert('active', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$PlatformUserStatusRequestToJson(
  PlatformUserStatusRequest instance,
) => <String, dynamic>{'active': instance.active};
