import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/screen_lock.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: desvincular lleva su tiempo y, al acabar, todavía
// tiene que poner al día lo que se ve.
final devicesEditorProvider = Provider<DevicesEditor>(DevicesEditor.new);

/// Quita el acceso a un dispositivo del centro y cambia cuándo se bloquean. Lanza
/// `SettingsFailure`.
class DevicesEditor {
  const DevicesEditor(this._ref);

  final Ref _ref;

  /// Si es el dispositivo que se está usando, la lista ya no se puede volver a leer: el
  /// servidor lo rechaza y eso es lo que cierra la sesión y lleva a vincularlo de nuevo.
  Future<void> unlink(String id) async {
    await _ref.read(devicesGatewayProvider).unlink(id);
    _ref.invalidate(centerDevicesProvider);
  }

  /// Cambia cuándo vuelven las tablets del centro a la pantalla de PIN.
  Future<void> saveScreenLock(ScreenLock lock) =>
      _ref.read(devicesGatewayProvider).saveScreenLock(lock);
}
