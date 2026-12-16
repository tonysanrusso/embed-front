import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_administrator.dart';
import '../domain/model/center_deletion_preview.dart';
import '../domain/model/center_detail.dart';
import '../domain/model/center_usage.dart';
import '../domain/model/new_center.dart';
import '../domain/port/center_gateway.dart';
import '../domain/port/centers_gateway.dart';

// Puertos de los centros. Quién los implementa se decide en la raíz de composición
// (lib/app/composition.dart), y los tests ponen sus dobles.

final centersGatewayProvider = Provider<CentersGateway>(
  (ref) =>
      throw UnimplementedError('centersGatewayProvider sin implementación'),
);

final centerGatewayProvider = Provider<CenterGateway>(
  (ref) => throw UnimplementedError('centerGatewayProvider sin implementación'),
);

/// Los países en los que se puede dar de alta un centro.
final countriesProvider = FutureProvider.autoDispose<List<Country>>(
  (ref) => ref.watch(centersGatewayProvider).countries(),
);

/// Un centro por dentro.
final centerDetailProvider = FutureProvider.autoDispose
    .family<CenterDetail, String>(
      (ref, centerId) => ref.watch(centerGatewayProvider).detail(centerId),
    );

/// Cuánto usa la plataforma.
final centerUsageProvider = FutureProvider.autoDispose
    .family<CenterUsage, String>(
      (ref, centerId) => ref.watch(centerGatewayProvider).usage(centerId),
    );

/// Quién entra a administrarlo.
final centerAdministratorsProvider = FutureProvider.autoDispose
    .family<List<CenterAdministrator>, String>(
      (ref, centerId) =>
          ref.watch(centerGatewayProvider).administrators(centerId),
    );

/// Lo que se borraría al eliminarlo.
final centerDeletionPreviewProvider = FutureProvider.autoDispose
    .family<CenterDeletionPreview, String>(
      (ref, centerId) =>
          ref.watch(centerGatewayProvider).deletionPreview(centerId),
    );

/// Cómo se llama cada tipo de centro, por su código.
final centerTypeNamesProvider = FutureProvider.autoDispose<Map<String, String>>(
  (ref) => ref.watch(centerGatewayProvider).centerTypeNames(),
);
