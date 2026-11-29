import '../model/client_term.dart';

/// Los términos con los que un centro llama a quien atiende. Las operaciones lanzan
/// `OfferingFailure`.
abstract interface class ClientTermsGateway {
  /// Todos, en el orden en que se ofrecen; también los retirados.
  Future<List<ClientTerm>> list();

  /// Guarda el término de ese código: lo crea si no existe y, si existe, lo cambia. Con
  /// [order] lo coloca ahí; sin él, conserva su sitio o va el último.
  Future<void> save(String code, ClientTermData data, {int? order});
}
