import '../model/center_type.dart';

/// Los tipos de centro de la plataforma. Las operaciones lanzan `OfferingFailure`.
abstract interface class CenterTypesGateway {
  /// Todos, en el orden en que se ofrecen; también los retirados.
  Future<List<CenterType>> list();

  /// Guarda el tipo de ese código: lo crea si no existe y, si existe, lo cambia. Con
  /// [order] lo coloca ahí; sin él, conserva su sitio o va el último.
  Future<void> save(String code, CenterTypeData data, {int? order});
}
