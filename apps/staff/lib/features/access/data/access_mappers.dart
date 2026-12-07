import 'package:embed_api/embed_api.dart' as dto;

import '../domain/model/employee_role.dart';
import '../domain/model/own_center.dart';
import '../domain/model/pin_employee.dart';
import '../domain/model/session_employee.dart';

// Traducción de los objetos del contrato al modelo del acceso. Es el único sitio de la
// funcionalidad que conoce los DTO generados.

extension SessionEmployeeMapper on dto.SessionEmployeeResponse {
  SessionEmployee toDomain() => SessionEmployee(
    id: id,
    fullName: fullName,
    roles: {for (final role in roles) role.toDomain()},
    clinicalPermission: clinicalPermission,
    schedulingPermission: schedulingPermission,
    chargingPermission: chargingPermission,
    hasPin: pinSet,
  );
}

extension EmployeeRoleMapper on dto.EmployeeRole {
  EmployeeRole toDomain() => switch (this) {
    dto.EmployeeRole.ADMIN => EmployeeRole.admin,
    dto.EmployeeRole.RECEPTION => EmployeeRole.reception,
    dto.EmployeeRole.PROFESSIONAL => EmployeeRole.professional,
  };
}

extension PinEmployeeMapper on dto.PinEmployeeResponse {
  PinEmployee toDomain() =>
      PinEmployee(id: id, fullName: fullName, hasPin: pinSet);
}

extension OwnCenterMapper on dto.OwnCenterResponse {
  OwnCenter toDomain() => OwnCenter(
    tradeName: tradeName,
    currency: currency,
    phonePrefix: phonePrefix,
    suspended: status == dto.OwnCenterStatus.SUSPENDED,
    sessionLockMinutes: sessionLockMinutes,
    lockOnScreenOff: lockOnScreenOff,
    clientTerm: ClientTerm(
      singular: clientTerm.singular,
      plural: clientTerm.plural,
      feminine: clientTerm.feminine,
    ),
    clinicalRecord: enabledModules.contains(
      dto.OwnCenterModule.CLINICAL_RECORD,
    ),
    clinicalPhotos: enabledModules.contains(
      dto.OwnCenterModule.CLINICAL_PHOTOS,
    ),
  );
}
