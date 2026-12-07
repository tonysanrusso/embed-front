import '../model/offered.dart';

/// Una lista de algo que la plataforma ofrece a los centros: [T] es cada cosa y [D] lo que
/// se dice de ella. Las operaciones lanzan `OfferingFailure`.
abstract interface class OfferedGateway<T extends Offered, D> {
  /// Todos, en el orden en que se ofrecen; también los retirados.
  Future<List<T>> list();

  /// Guarda el de ese código: lo crea si no existe y, si existe, lo cambia. Con [order] lo
  /// coloca ahí; sin él, conserva su sitio o va el último.
  Future<void> save(String code, D data, {int? order});
}
