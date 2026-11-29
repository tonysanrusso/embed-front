// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_administrator_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterAdministratorResponse _$CenterAdministratorResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CenterAdministratorResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'employeeId',
      'fullName',
      'loginEmail',
      'active',
      'invitationPending',
    ],
  );
  final val = CenterAdministratorResponse(
    employeeId: $checkedConvert('employeeId', (v) => v as String),
    fullName: $checkedConvert('fullName', (v) => v as String),
    loginEmail: $checkedConvert('loginEmail', (v) => v as String),
    active: $checkedConvert('active', (v) => v as bool),
    invitationPending: $checkedConvert('invitationPending', (v) => v as bool),
    lastLoginAt: $checkedConvert(
      'lastLoginAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CenterAdministratorResponseToJson(
  CenterAdministratorResponse instance,
) => <String, dynamic>{
  'employeeId': instance.employeeId,
  'fullName': instance.fullName,
  'loginEmail': instance.loginEmail,
  'active': instance.active,
  'invitationPending': instance.invitationPending,
  'lastLoginAt': ?instance.lastLoginAt?.toIso8601String(),
};
