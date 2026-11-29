import '../model/offline_action.dart';

/// Donde la tablet guarda lo que se apunta sin conexión hasta que se envía. Sobrevive a que
/// la app se cierre, y va cifrado.
abstract interface class OfflineOutbox {
  Future<List<OfflineAction>> read();

  Future<void> write(List<OfflineAction> actions);
}
