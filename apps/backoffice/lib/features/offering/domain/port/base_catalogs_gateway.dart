import '../model/base_catalog.dart';
import '../model/offer_country.dart';

/// Los catálogos base de la plataforma. Las operaciones lanzan `OfferingFailure`.
abstract interface class BaseCatalogsGateway {
  /// Los países en los que opera la plataforma, por nombre.
  Future<List<OfferCountry>> countries();

  /// Los catálogos de ese país: como mucho, uno por tipo de centro.
  Future<List<BaseCatalog>> list(String countryCode);

  /// Crea o sustituye entero el catálogo de ese país y de su tipo de centro. [name] es
  /// cómo lo llama el servidor: el nombre de su tipo.
  Future<void> save(
    String countryCode,
    BaseCatalog catalog, {
    required String name,
  });
}
