import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;

import '../../../core/api/panel_client.dart';
import '../domain/model/base_catalog.dart';
import '../domain/model/offer_country.dart';
import '../domain/port/base_catalogs_gateway.dart';
import 'offering_api_support.dart';

/// Los catálogos base, contra la API del panel.
class BaseCatalogsApiGateway implements BaseCatalogsGateway {
  const BaseCatalogsApiGateway(this._client);

  final PanelClient _client;

  /// El contrato trae los servicios seguidos, cada uno con el nombre de su categoría:
  /// aquí se agrupan, con las categorías en el orden en que aparecen.
  static List<CatalogCategory> _categories(List<dto.BaseCatalogService> flat) {
    final byName = <String, List<CatalogService>>{};
    for (final service in flat) {
      byName
          .putIfAbsent(service.categoryName, () => [])
          .add(
            CatalogService(
              name: service.name,
              minutes: service.durationMinutes,
            ),
          );
    }
    return [
      for (final MapEntry(key: name, value: services) in byName.entries)
        CatalogCategory(name: name, services: services),
    ];
  }

  @override
  Future<List<OfferCountry>> countries() => guardOffering(() async {
    final countries = await _client.send(
      (api) => api.getBackofficeCentersApi().listCountries(),
    );
    return [
      for (final country in countries)
        OfferCountry(code: country.code, name: country.name),
    ];
  });

  @override
  Future<List<BaseCatalog>> list(String countryCode) => guardOffering(() async {
    final catalogs = await _client.send(
      (api) => api.getBackofficeContentApi().listBaseCatalogs(
        countryCode: countryCode,
      ),
    );
    return [
      for (final catalog in catalogs)
        BaseCatalog(
          centerType: catalog.centerType,
          active: catalog.active,
          categories: _categories(catalog.services),
        ),
    ];
  });

  @override
  Future<void> save(
    String countryCode,
    BaseCatalog catalog, {
    required String name,
  }) {
    final clean = catalog.cleaned;
    return guardOffering(
      () => _client.send(
        (api) => api.getBackofficeContentApi().saveBaseCatalog(
          countryCode: countryCode,
          centerType: clean.centerType,
          baseCatalogRequest: dto.BaseCatalogRequest(
            name: name,
            active: clean.active,
            services: [
              for (final category in clean.categories)
                for (final service in category.services)
                  dto.BaseCatalogService(
                    categoryName: category.name,
                    name: service.name,
                    // Sin duración no se llega aquí: el editor no deja guardar.
                    durationMinutes: service.minutes!,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
