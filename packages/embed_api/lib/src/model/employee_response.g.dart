// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeResponse _$EmployeeResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EmployeeResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'pinSet',
          'roles',
          'clinicalPermission',
          'schedulingPermission',
          'active',
        ],
      );
      final val = EmployeeResponse(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        pinSet: $checkedConvert('pinSet', (v) => v as bool),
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
              .toList(),
        ),
        clinicalPermission: $checkedConvert(
          'clinicalPermission',
          (v) => v as bool,
        ),
        schedulingPermission: $checkedConvert(
          'schedulingPermission',
          (v) => v as bool,
        ),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$EmployeeResponseToJson(EmployeeResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'pinSet': instance.pinSet,
      'identityDocumentType': ?instance.identityDocumentType,
      'identityDocumentNumber': ?instance.identityDocumentNumber,
      'phone': ?instance.phone,
      'email': ?instance.email,
      'licenseNumber': ?instance.licenseNumber,
      'levelId': ?instance.levelId,
      'color': ?instance.color,
      'roles': instance.roles.map((e) => _$EmployeeRoleEnumMap[e]!).toList(),
      'clinicalPermission': instance.clinicalPermission,
      'schedulingPermission': instance.schedulingPermission,
      'active': instance.active,
    };

const _$EmployeeRoleEnumMap = {
  EmployeeRole.ADMIN: 'ADMIN',
  EmployeeRole.RECEPTION: 'RECEPTION',
  EmployeeRole.PROFESSIONAL: 'PROFESSIONAL',
};
