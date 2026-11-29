import 'package:embed_backoffice/features/offering/domain/model/base_catalog.dart';
import 'package:embed_backoffice/features/offering/domain/model/offer_country.dart';
import 'package:embed_backoffice/features/offering/domain/model/offering_failure.dart';
import 'package:embed_backoffice/features/offering/domain/port/base_catalogs_gateway.dart';

/// Los catálogos base, en memoria: uno por país y tipo de centro, y guardar lo sustituye.
class FakeBaseCatalogsGateway implements BaseCatalogsGateway {
  FakeBaseCatalogsGateway({
    Map<String, List<BaseCatalog>> catalogs = const {},
    this.availableCountries = const [OfferCountry(code: 'PE', name: 'Perú')],
  }) : _catalogs = {
         for (final MapEntry(key: country, value: list) in catalogs.entries)
           country: {for (final catalog in list) catalog.centerType: catalog},
       };

  final Map<String, Map<String, BaseCatalog>> _catalogs;
  final List<OfferCountry> availableCountries;

  /// Lo que falla cada guardado, mientras esté puesto.
  OfferingFailure? saveFailure;

  /// Con qué nombre se ha guardado cada catálogo, por su tipo de centro.
  final savedNames = <String, String>{};

  BaseCatalog? of(String countryCode, String centerType) =>
      _catalogs[countryCode]?[centerType];

  @override
  Future<List<OfferCountry>> countries() async => availableCountries;

  @override
  Future<List<BaseCatalog>> list(String countryCode) async => [
    ...?_catalogs[countryCode]?.values,
  ];

  @override
  Future<void> save(
    String countryCode,
    BaseCatalog catalog, {
    required String name,
  }) async {
    final failure = saveFailure;
    if (failure != null) {
      throw failure;
    }
    savedNames[catalog.centerType] = name;
    // Como el adaptador de verdad: llega al servidor ya sin las filas en blanco.
    _catalogs.putIfAbsent(countryCode, () => {})[catalog.centerType] =
        catalog.cleaned;
  }
}
