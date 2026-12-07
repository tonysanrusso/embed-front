// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeCreateRequest _$EmployeeCreateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EmployeeCreateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['fullName', 'roles']);
  final val = EmployeeCreateRequest(
    fullName: $checkedConvert('fullName', (v) => v as String),
    identityDocumentType: $checkedConvert(
      'identityDocumentType',
      (v) => v as String?,
    ),
    identityDocumentNumber: $checkedConvert(
      'identityDocumentNumber',
      (v) => v as String?,
    ),
    phone: $checkedConvert('phone', (v) => v as String?),
    email: $checkedConvert('email', (v) => v as String?),
    licenseNumber: $checkedConvert('licenseNumber', (v) => v as String?),
    levelId: $checkedConvert('levelId', (v) => v as String?),
    color: $checkedConvert('color', (v) => v as String?),
    roles: $checkedConvert(
      'roles',
      (v) => (v as List<dynamic>)
          .map((e) => $enumDecode(_$EmployeeRoleEnumMap, e))
          .toSet(),
    ),
    clinicalPermission: $checkedConvert(
      'clinicalPermission',
      (v) => v as bool?,
    ),
    schedulingPermission: $checkedConvert(
      'schedulingPermission',
      (v) => v as bool? ?? false,
    ),
    chargingPermission: $checkedConvert(
      'chargingPermission',
      (v) => v as bool? ?? false,
    ),
  );
  return val;
});

Map<String, dynamic> _$EmployeeCreateRequestToJson(
  EmployeeCreateRequest instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'identityDocumentType': ?instance.identityDocumentType,
  'identityDocumentNumber': ?instance.identityDocumentNumber,
  'phone': ?instance.phone,
  'email': ?instance.email,
  'licenseNumber': ?instance.licenseNumber,
  'levelId': ?instance.levelId,
  'color': ?instance.color,
  'roles': instance.roles.map((e) => _$EmployeeRoleEnumMap[e]!).toList(),
  'clinicalPermission': ?instance.clinicalPermission,
  'schedulingPermission': ?instance.schedulingPermission,
  'chargingPermission': ?instance.chargingPermission,
};

const _$EmployeeRoleEnumMap = {
  EmployeeRole.ADMIN: 'ADMIN',
  EmployeeRole.RECEPTION: 'RECEPTION',
  EmployeeRole.PROFESSIONAL: 'PROFESSIONAL',
};
