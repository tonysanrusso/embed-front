import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/base_catalog.dart';
import '../domain/model/base_text.dart';
import '../domain/model/offer_country.dart';
import '../domain/port/base_catalogs_gateway.dart';
import '../domain/port/base_texts_gateway.dart';
import '../domain/port/center_types_gateway.dart';
import '../domain/port/client_terms_gateway.dart';

// Puertos de lo que se ofrece a los centros. Quién los implementa se decide en la raíz de
// composición (lib/app/composition.dart), y los tests ponen sus dobles.

final centerTypesGatewayProvider = Provider<CenterTypesGateway>(
  (ref) =>
      throw UnimplementedError('centerTypesGatewayProvider sin implementación'),
);

final clientTermsGatewayProvider = Provider<ClientTermsGateway>(
  (ref) =>
      throw UnimplementedError('clientTermsGatewayProvider sin implementación'),
);

final baseCatalogsGatewayProvider = Provider<BaseCatalogsGateway>(
  (ref) => throw UnimplementedError(
    'baseCatalogsGatewayProvider sin implementación',
  ),
);

final baseTextsGatewayProvider = Provider<BaseTextsGateway>(
  (ref) =>
      throw UnimplementedError('baseTextsGatewayProvider sin implementación'),
);

/// Los países para los que se ofrece algo a los centros.
final offerCountriesProvider = FutureProvider.autoDispose<List<OfferCountry>>(
  (ref) => ref.watch(baseCatalogsGatewayProvider).countries(),
);

/// Los catálogos base de un país.
final baseCatalogsProvider = FutureProvider.autoDispose
    .family<List<BaseCatalog>, String>(
      (ref, countryCode) =>
          ref.watch(baseCatalogsGatewayProvider).list(countryCode),
    );

/// Los textos base de un país.
final baseTextsProvider = FutureProvider.autoDispose
    .family<List<BaseText>, String>(
      (ref, countryCode) =>
          ref.watch(baseTextsGatewayProvider).list(countryCode),
    );
