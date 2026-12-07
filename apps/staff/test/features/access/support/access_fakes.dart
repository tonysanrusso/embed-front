import 'dart:async';

import 'package:embed_staff/features/access/domain/model/pin_roster.dart';
import 'package:embed_staff/features/access/domain/model/access_failure.dart';
import 'package:embed_staff/features/access/domain/model/app_version.dart';
import 'package:embed_staff/features/access/domain/model/employee_role.dart';
import 'package:embed_staff/features/access/domain/model/own_center.dart';
import 'package:embed_staff/features/access/domain/model/pin_employee.dart';
import 'package:embed_staff/features/access/domain/model/session_cut.dart';
import 'package:embed_staff/features/access/domain/model/session_employee.dart';
import 'package:embed_staff/features/access/domain/port/access_gateway.dart';
import 'package:embed_staff/features/access/domain/port/device_token_store.dart';
import 'package:embed_staff/features/access/domain/port/identity_provider.dart';
import 'package:embed_staff/features/access/domain/port/installed_app.dart';

const valeria = SessionEmployee(
  id: 'valeria',
  fullName: 'Valeria Quispe',
  roles: {EmployeeRole.admin, EmployeeRole.professional},
  clinicalPermission: true,
  schedulingPermission: false,
  chargingPermission: false,
  hasPin: true,
);

/// Valeria recién dada de alta: entra con su cuenta y aún no tiene PIN.
const valeriaWithoutPin = SessionEmployee(
  id: 'valeria',
  fullName: 'Valeria Quispe',
  roles: {EmployeeRole.admin, EmployeeRole.professional},
  clinicalPermission: true,
  schedulingPermission: false,
  chargingPermission: false,
  hasPin: false,
);

const rosa = SessionEmployee(
  id: 'rosa',
  fullName: 'Rosa Mendoza',
  roles: {EmployeeRole.reception},
  clinicalPermission: false,
  schedulingPermission: false,
  chargingPermission: false,
  hasPin: true,
);

const lumiere = OwnCenter(
  tradeName: 'Estética Lumière',
  phonePrefix: '+51',
  currency: 'PEN',
  suspended: false,
  sessionLockMinutes: 3,
  lockOnScreenOff: true,
  clientTerm: ClientTerm(
    singular: 'clienta',
    plural: 'clientas',
    feminine: true,
  ),
  clinicalRecord: true,
  clinicalPhotos: true,
);

/// Un servidor de mentira: el equipo de un centro, con sus PIN.
class FakeAccessGateway implements AccessGateway {
  /// El centro, como está ahora en el servidor.
  OwnCenter center = lumiere;

  final _cuts = StreamController<SessionCut>.broadcast();
  final pins = {'valeria': '2580', 'rosa': '1357'};

  /// Hay una sesión abierta en el «servidor».
  bool sessionOpen = false;

  /// Nombres con los que se ha vinculado un dispositivo.
  final linkedNames = <String>[];

  /// La versión mínima que admite el «servidor».
  AppVersion minVersion = const AppVersion(1, 0, 0);

  /// El «servidor» no responde a la consulta de la versión.
  bool versionUnreachable = false;

  void cut(SessionCut cut) => _cuts.add(cut);

  @override
  Future<AppVersion> minSupportedVersion() async {
    if (versionUnreachable) {
      throw const AccessFailure(AccessFailureReason.unreachable);
    }
    return minVersion;
  }

  @override
  Stream<SessionCut> get sessionCuts => _cuts.stream;

  @override
  Future<String> linkDevice({
    required String identityToken,
    required String deviceName,
  }) async {
    linkedNames.add(deviceName);
    return 'token-de-$deviceName';
  }

  @override
  Future<SessionEmployee> openAdministratorSession({
    required String identityToken,
    required String deviceToken,
  }) async {
    sessionOpen = true;
    return administratorHasPin ? valeria : valeriaWithoutPin;
  }

  /// Quien administra ya tiene PIN al entrar con su cuenta.
  bool administratorHasPin = true;

  /// Lo que falla la siguiente consulta del equipo de la pantalla de PIN, si se pone.
  AccessFailure? rosterFailure;

  @override
  Future<PinRoster> pinRoster({required String deviceToken}) async {
    final failure = rosterFailure;
    if (failure != null) {
      rosterFailure = null;
      throw failure;
    }
    return PinRoster(centerName: 'Estética Lumière', employees: roster);
  }

  /// Quienes salen en la pantalla de PIN.
  List<PinEmployee> roster = const [
    PinEmployee(id: 'rosa', fullName: 'Rosa Mendoza', hasPin: true),
    PinEmployee(id: 'valeria', fullName: 'Valeria Quispe', hasPin: true),
  ];

  @override
  Future<SessionEmployee> loginWithPin({
    required String deviceToken,
    required String employeeId,
    required String pin,
  }) async {
    if (pins[employeeId] != pin) {
      throw const AccessFailure(AccessFailureReason.wrongPin);
    }
    sessionOpen = true;
    return employeeId == 'rosa' ? rosa : valeria;
  }

  @override
  Future<OwnCenter> ownCenter() async => center;

  @override
  Future<void> changeOwnPin({
    required String? currentPin,
    required String newPin,
  }) async {
    pinChanges.add((current: currentPin, next: newPin));
  }

  /// Los cambios de PIN propio pedidos: el actual (`null` si no tenía) y el nuevo.
  final pinChanges = <({String? current, String next})>[];

  @override
  void closeSession() => sessionOpen = false;
}

class FakeInstalledApp implements InstalledApp {
  AppVersion installed = const AppVersion(1, 0, 0);

  @override
  Future<AppVersion> version() async => installed;
}

class FakeIdentityProvider implements IdentityProvider {
  /// `null` simula que la persona abandona la identificación.
  String? token = 'token-de-identidad';

  @override
  Future<String?> signIn() async => token;
}

class MemoryDeviceTokenStore implements DeviceTokenStore {
  MemoryDeviceTokenStore([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String deviceToken) async => token = deviceToken;

  @override
  Future<void> clear() async => token = null;
}
