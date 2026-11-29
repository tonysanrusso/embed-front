import '../model/center_devices.dart';
import '../model/screen_lock.dart';

/// Los dispositivos vinculados al centro. Las operaciones lanzan `SettingsFailure`.
abstract interface class DevicesGateway {
  /// Todos: los que tienen acceso y los que lo perdieron.
  Future<CenterDevices> devices();

  /// Le quita el acceso al instante. Hacerlo con uno que ya no lo tenía no es un error.
  Future<void> unlink(String id);

  /// Cambia cuándo vuelven todas las tablets del centro a la pantalla de PIN.
  Future<void> saveScreenLock(ScreenLock lock);
}
