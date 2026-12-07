// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_user_invite_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformUserInviteRequest _$PlatformUserInviteRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PlatformUserInviteRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['email', 'fullName', 'role']);
  final val = PlatformUserInviteRequest(
    email: $checkedConvert('email', (v) => v as String),
    fullName: $checkedConvert('fullName', (v) => v as String),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(_$PlatformUserRoleEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$PlatformUserInviteRequestToJson(
  PlatformUserInviteRequest instance,
) => <String, dynamic>{
  'email': instance.email,
  'fullName': instance.fullName,
  'role': _$PlatformUserRoleEnumMap[instance.role]!,
};

const _$PlatformUserRoleEnumMap = {
  PlatformUserRole.SUPERADMIN: 'SUPERADMIN',
  PlatformUserRole.SUPPORT: 'SUPPORT',
};
