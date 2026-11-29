import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/app_version.dart';
import '../domain/port/app_versions_gateway.dart';

// Puerto de la configuración de la plataforma. Quién lo implementa se decide en la raíz de
// composición (lib/app/composition.dart), y los tests ponen su doble.

final appVersionsGatewayProvider = Provider<AppVersionsGateway>(
  (ref) =>
      throw UnimplementedError('appVersionsGatewayProvider sin implementación'),
);

/// La versión mínima de la app en cada sitio.
final appVersionsProvider = FutureProvider.autoDispose<List<AppVersion>>(
  (ref) => ref.watch(appVersionsGatewayProvider).list(),
);

final appVersionsEditorProvider = Provider<AppVersionsEditor>(
  AppVersionsEditor.new,
);

/// Cambia la versión mínima y espera a ver cómo queda.
class AppVersionsEditor {
  const AppVersionsEditor(this._ref);

  final Ref _ref;

  Future<void> setMinimum(AppKind kind, String minimum) async {
    await _ref
        .read(appVersionsGatewayProvider)
        .setMinimum(kind, minimum.trim());
    _ref.invalidate(appVersionsProvider);
    await _ref.read(appVersionsProvider.future);
  }
}
