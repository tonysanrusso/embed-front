import '../model/center_resources.dart';

/// Los espacios y las máquinas del centro. Las operaciones lanzan `SettingsFailure`.
abstract interface class ResourcesGateway {
  Future<CenterResources> resources();

  /// Añade un espacio o una máquina, al final de los que ya hay.
  Future<void> add(ResourceKind kind, String name);

  Future<void> rename(ResourceKind kind, String id, String name);

  /// Sube o baja uno un sitio en su lista: -1, arriba; 1, abajo.
  Future<void> move(ResourceKind kind, String id, int step);

  /// Lo retira. No se puede si un servicio que se ofrece lo necesita.
  Future<void> remove(ResourceKind kind, String id);

  /// Los bloqueos que quedan por delante, a un año vista.
  Future<ResourceBlocks> blocks();

  /// Bloquea un espacio o una máquina un rato: mientras dura no se reserva nada que lo
  /// necesite.
  Future<void> block(ResourceBlockData data);

  Future<void> unblock(String id);
}
