import '../model/catalog.dart';

/// El catálogo del centro. Las operaciones lanzan `SettingsFailure`.
abstract interface class CatalogGateway {
  Future<Catalog> catalog();

  Future<ServiceSheet> service(String id);

  /// Da de alta un servicio y devuelve su ficha.
  Future<ServiceSheet> addService(ServiceBasics basics);

  /// Cambia lo esencial de un servicio; lo demás que tenga se conserva como está.
  Future<ServiceSheet> saveService(String id, ServiceBasics basics);

  /// Deja las variantes del servicio como se indica: las que no vengan dejan de usarse.
  Future<ServiceSheet> saveVariants(String id, List<ServiceVariant> variants);

  /// Deja los precios por nivel y por persona como se indica.
  Future<ServiceSheet> savePrices(
    String id, {
    required Map<String, double> levelPrices,
    required Map<String, double> professionalPrices,
  });

  /// Cambia cómo transcurre el servicio: sus fases, la limpieza y los días entre sesiones.
  Future<ServiceSheet> saveTiming(String id, ServiceTiming timing);

  /// Cambia el adelanto que se pide al reservarlo.
  Future<ServiceSheet> saveDeposit(String id, ServiceDeposit deposit);

  /// Cambia dónde se puede hacer el servicio y qué máquinas necesita.
  Future<ServiceSheet> saveResources(
    String id, {
    required Set<String> roomIds,
    required Set<String> equipmentIds,
  });

  /// Cambia lo que el servicio pide a la clienta y lo que se apunta al terminar.
  Future<ServiceSheet> saveRequirements(
    String id,
    ServiceRequirements requirements,
  );

  Future<ProductItem> addProduct(ProductData data);

  Future<ProductItem> saveProduct(String id, ProductData data);

  /// Sube ([step] −1) o baja (+1) un servicio dentro de su categoría, entre los que se
  /// ofrecen. Es el orden en que se ven al reservar y en el catálogo.
  Future<void> moveService(String id, int step);

  /// Lo mismo con un producto, entre los que se venden de su categoría.
  Future<void> moveProduct(String id, int step);

  /// Añade una categoría y la devuelve: quien la crea desde una ficha la deja elegida.
  Future<CatalogCategory> addCategory(CatalogKind kind, String name);

  Future<void> renameCategory(String id, String name);

  /// Quita una categoría. No se puede mientras tenga servicios o productos en uso.
  Future<void> removeCategory(String id);
}
