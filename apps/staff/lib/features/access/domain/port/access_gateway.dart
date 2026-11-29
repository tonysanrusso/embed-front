import '../model/app_version.dart';
import '../model/own_center.dart';
import '../model/pin_roster.dart';
import '../model/session_cut.dart';
import '../model/session_employee.dart';

/// Lo que el acceso necesita del servidor.
///
/// Las operaciones lanzan `AccessFailure`. Mientras hay una sesión abierta, la
/// implementación la recuerda y la usa en las operaciones que la exigen.
abstract interface class AccessGateway {
  /// Avisa cuando el servidor corta la sesión, sea cual sea la operación que lo descubre.
  Stream<SessionCut> get sessionCuts;

  /// La versión mínima de la app que el servidor admite en esta plataforma.
  Future<AppVersion> minSupportedVersion();

  /// Vincula este dispositivo al centro de la administradora identificada.
  ///
  /// Devuelve el token del dispositivo, que solo se entrega esta vez.
  Future<String> linkDevice({
    required String identityToken,
    required String deviceName,
  });

  /// Abre la sesión de una administradora que se ha identificado con su cuenta.
  Future<SessionEmployee> openAdministratorSession({
    required String identityToken,
    required String deviceToken,
  });

  /// El centro de este dispositivo y las personas que pueden entrar en él con PIN.
  Future<PinRoster> pinRoster({required String deviceToken});

  /// Abre la sesión de una persona con su PIN.
  Future<SessionEmployee> loginWithPin({
    required String deviceToken,
    required String employeeId,
    required String pin,
  });

  /// El centro de quien tiene la sesión abierta.
  Future<OwnCenter> ownCenter();

  /// Cambia el PIN de quien tiene la sesión abierta.
  /// Pone o cambia el PIN propio. [currentPin] es `null` si aún no tiene ninguno.
  Future<void> changeOwnPin({
    required String? currentPin,
    required String newPin,
  });

  /// Olvida la sesión abierta. Las operaciones que la exigen dejan de funcionar.
  void closeSession();
}
