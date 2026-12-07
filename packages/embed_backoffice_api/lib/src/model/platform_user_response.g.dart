// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformUserResponse _$PlatformUserResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PlatformUserResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'email', 'fullName', 'role', 'active'],
  );
  final val = PlatformUserResponse(
    id: $checkedConvert('id', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String),
    fullName: $checkedConvert('fullName', (v) => v as String),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(_$PlatformUserRoleEnumMap, v),
    ),
    active: $checkedConvert('active', (v) => v as bool),
    lastLoginAt: $checkedConvert(
      'lastLoginAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$PlatformUserResponseToJson(
  PlatformUserResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'fullName': instance.fullName,
  'role': _$PlatformUserRoleEnumMap[instance.role]!,
  'active': instance.active,
  'lastLoginAt': ?instance.lastLoginAt?.toIso8601String(),
};

const _$PlatformUserRoleEnumMap = {
  PlatformUserRole.SUPERADMIN: 'SUPERADMIN',
  PlatformUserRole.SUPPORT: 'SUPPORT',
};
