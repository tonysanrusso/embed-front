import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/catalog.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final catalogEditorProvider = Provider<CatalogEditor>(CatalogEditor.new);

/// Cambia el catálogo del centro. Las operaciones lanzan `SettingsFailure`.
class CatalogEditor {
  const CatalogEditor(this._ref);

  final Ref _ref;

  Future<ServiceSheet> addService(ServiceBasics basics) async {
    final added = await _ref.read(catalogGatewayProvider).addService(basics);
    _ref.invalidate(catalogProvider);
    return added;
  }

  Future<ServiceSheet> saveService(String id, ServiceBasics basics) async {
    final saved = await _ref
        .read(catalogGatewayProvider)
        .saveService(id, basics);
    _refreshService(id);
    return saved;
  }

  Future<ServiceSheet> saveVariants(
    String id,
    List<ServiceVariant> variants,
  ) async {
    final saved = await _ref
        .read(catalogGatewayProvider)
        .saveVariants(id, variants);
    _refreshService(id);
    return saved;
  }

  Future<ServiceSheet> savePrices(
    String id, {
    required Map<String, double> levelPrices,
    required Map<String, double> professionalPrices,
  }) async {
    final saved = await _ref
        .read(catalogGatewayProvider)
        .savePrices(
          id,
          levelPrices: levelPrices,
          professionalPrices: professionalPrices,
        );
    _refreshService(id);
    return saved;
  }

  Future<ServiceSheet> saveTiming(String id, ServiceTiming timing) async {
    final saved = await _ref
        .read(catalogGatewayProvider)
        .saveTiming(id, timing);
    _refreshService(id);
    return saved;
  }

  Future<ServiceSheet> saveDeposit(String id, ServiceDeposit deposit) async {
    final saved = await _ref
        .read(catalogGatewayProvider)
        .saveDeposit(id, deposit);
    _refreshService(id);
    return saved;
  }

  Future<ServiceSheet> saveResources(
    String id, {
    required Set<String> roomIds,
    required Set<String> equipmentIds,
  }) async {
    final saved = await _ref
        .read(catalogGatewayProvider)
        .saveResources(id, roomIds: roomIds, equipmentIds: equipmentIds);
    _refreshService(id);
    return saved;
  }

  Future<ServiceSheet> saveRequirements(
    String id,
    ServiceRequirements requirements,
  ) async {
    final saved = await _ref
        .read(catalogGatewayProvider)
        .saveRequirements(id, requirements);
    _refreshService(id);
    return saved;
  }

  void _refreshService(String id) => _ref
    ..invalidate(catalogProvider)
    ..invalidate(serviceSheetProvider(id));

  Future<ProductItem> addProduct(ProductData data) async {
    final added = await _ref.read(catalogGatewayProvider).addProduct(data);
    _ref.invalidate(catalogProvider);
    return added;
  }

  Future<ProductItem> saveProduct(String id, ProductData data) async {
    final saved = await _ref.read(catalogGatewayProvider).saveProduct(id, data);
    _ref.invalidate(catalogProvider);
    return saved;
  }

  Future<CatalogCategory> addCategory(CatalogKind kind, String name) async {
    final added = await _ref
        .read(catalogGatewayProvider)
        .addCategory(kind, name);
    _ref.invalidate(catalogProvider);
    return added;
  }

  Future<void> renameCategory(String id, String name) async {
    await _ref.read(catalogGatewayProvider).renameCategory(id, name);
    _ref.invalidate(catalogProvider);
  }

  Future<void> removeCategory(String id) async {
    await _ref.read(catalogGatewayProvider).removeCategory(id);
    _ref.invalidate(catalogProvider);
  }
}
