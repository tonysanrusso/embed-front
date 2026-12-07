// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_employee_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionEmployeeResponse _$SessionEmployeeResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SessionEmployeeResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'centerId',
      'fullName',
      'roles',
      'clinicalPermission',
      'schedulingPermission',
      'chargingPermission',
      'pinSet',
    ],
  );
  final val = SessionEmployeeResponse(
    id: $checkedConvert('id', (v) => v as String),
    centerId: $checkedConvert('centerId', (v) => v as String),
    deviceId: $checkedConvert('deviceId', (v) => v as String?),
    fullName: $checkedConvert('fullName', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String?),
    roles: $checkedConvert(
      'roles',
      (v) => (v as List<dynamic>)
          .map((e) => $enumDecode(_$EmployeeRoleEnumMap, e))
          .toList(),
    ),
    clinicalPermission: $checkedConvert('clinicalPermission', (v) => v as bool),
    schedulingPermission: $checkedConvert(
      'schedulingPermission',
      (v) => v as bool,
    ),
    chargingPermission: $checkedConvert('chargingPermission', (v) => v as bool),
    pinSet: $checkedConvert('pinSet', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$SessionEmployeeResponseToJson(
  SessionEmployeeResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'centerId': instance.centerId,
  'deviceId': ?instance.deviceId,
  'fullName': instance.fullName,
  'email': ?instance.email,
  'roles': instance.roles.map((e) => _$EmployeeRoleEnumMap[e]!).toList(),
  'clinicalPermission': instance.clinicalPermission,
  'schedulingPermission': instance.schedulingPermission,
  'chargingPermission': instance.chargingPermission,
  'pinSet': instance.pinSet,
};

const _$EmployeeRoleEnumMap = {
  EmployeeRole.ADMIN: 'ADMIN',
  EmployeeRole.RECEPTION: 'RECEPTION',
  EmployeeRole.PROFESSIONAL: 'PROFESSIONAL',
};
