import '../model/center_setup.dart';

/// La puesta en marcha del centro. Las operaciones lanzan `SettingsFailure`.
abstract interface class SetupGateway {
  Future<SetupProgress> progress();

  /// Marca a mano un paso: hecho si no deja rastro, descartado si es opcional, o
  /// pendiente para quitarle la marca.
  Future<void> mark(SetupStep step, SetupStatus status);

  /// Los servicios que la plataforma propone a un centro como este.
  Future<List<BaseService>> baseCatalog();

  /// Crea en el catálogo del centro los servicios elegidos y devuelve cuántos. Los que
  /// ya tenía con ese nombre no se repiten.
  Future<int> adopt(BaseCatalogChoice choice);
}
