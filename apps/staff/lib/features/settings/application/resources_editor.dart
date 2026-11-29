import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_resources.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final resourcesEditorProvider = Provider<ResourcesEditor>(ResourcesEditor.new);

/// Cambia los espacios y las máquinas del centro. Las operaciones lanzan
/// `SettingsFailure`.
class ResourcesEditor {
  const ResourcesEditor(this._ref);

  final Ref _ref;

  Future<void> add(ResourceKind kind, String name) async {
    await _ref.read(resourcesGatewayProvider).add(kind, name);
    _refresh();
  }

  Future<void> rename(ResourceKind kind, String id, String name) async {
    await _ref.read(resourcesGatewayProvider).rename(kind, id, name);
    _refresh();
  }

  Future<void> move(ResourceKind kind, String id, int step) async {
    await _ref.read(resourcesGatewayProvider).move(kind, id, step);
    _refresh();
  }

  Future<void> remove(ResourceKind kind, String id) async {
    await _ref.read(resourcesGatewayProvider).remove(kind, id);
    _refresh();
  }

  /// Bloquea un espacio o una máquina un rato, y dice a cuántas citas ya reservadas ha
  /// dejado encima: el servidor no las cancela.
  Future<int> block(ResourceBlockData data) async {
    await _ref.read(resourcesGatewayProvider).block(data);
    _ref.invalidate(resourceBlocksProvider);
    return _ref
        .read(scheduleGatewayProvider)
        .affectedAppointmentsBetween(data.from, data.to);
  }

  Future<void> unblock(String id) async {
    await _ref.read(resourcesGatewayProvider).unblock(id);
    _ref.invalidate(resourceBlocksProvider);
  }

  // Los servicios eligen entre ellos: su catálogo también los tiene leídos.
  // Y un bloqueo se enseña con el nombre de lo que bloquea.
  void _refresh() => _ref
    ..invalidate(centerResourcesProvider)
    ..invalidate(resourceBlocksProvider)
    ..invalidate(catalogProvider);
}
