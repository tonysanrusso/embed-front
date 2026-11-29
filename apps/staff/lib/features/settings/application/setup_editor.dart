import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_setup.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final setupEditorProvider = Provider<SetupEditor>(SetupEditor.new);

/// Lleva la puesta en marcha del centro. Las operaciones lanzan `SettingsFailure`.
class SetupEditor {
  const SetupEditor(this._ref);

  final Ref _ref;

  Future<void> mark(SetupStep step, SetupStatus status) async {
    await _ref.read(setupGatewayProvider).mark(step, status);
    _ref.invalidate(setupProgressProvider);
  }

  /// Adopta servicios del catálogo base y devuelve cuántos se han creado. Cambia el
  /// catálogo del centro y, con él, lo que le falta a la puesta en marcha.
  Future<int> adopt(BaseCatalogChoice choice) async {
    final created = await _ref.read(setupGatewayProvider).adopt(choice);
    _ref
      ..invalidate(catalogProvider)
      ..invalidate(setupProgressProvider);
    return created;
  }
}
