import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/base_catalog.dart';
import 'offering_ports.dart';

// No es autoDispose: quien lo usa puede dejar de mirar a mitad de guardar.
final baseCatalogEditorProvider = Provider<BaseCatalogEditor>(
  BaseCatalogEditor.new,
);

/// Guarda el catálogo base de un tipo de centro y deja al día la lista de su país. Lanza
/// `OfferingFailure`.
class BaseCatalogEditor {
  const BaseCatalogEditor(this._ref);

  final Ref _ref;

  Future<void> save(
    String countryCode,
    BaseCatalog catalog, {
    required String typeName,
  }) async {
    await _ref
        .read(baseCatalogsGatewayProvider)
        .save(countryCode, catalog, name: typeName);
    _ref.invalidate(baseCatalogsProvider(countryCode));
  }
}
