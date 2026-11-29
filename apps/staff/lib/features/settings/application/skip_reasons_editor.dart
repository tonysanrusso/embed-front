import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/skip_reasons.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final skipReasonsEditorProvider = Provider<SkipReasonsEditor>(
  SkipReasonsEditor.new,
);

/// Cambia los motivos que el centro ofrece al saltarse un paso. Las operaciones lanzan
/// `SettingsFailure`.
class SkipReasonsEditor {
  const SkipReasonsEditor(this._ref);

  final Ref _ref;

  Future<void> add(SkipStep step, String description) async {
    await _ref.read(skipReasonsGatewayProvider).add(step, description);
    _ref.invalidate(centerSkipReasonsProvider);
  }

  Future<void> rename(String id, String description) async {
    await _ref.read(skipReasonsGatewayProvider).rename(id, description);
    _ref.invalidate(centerSkipReasonsProvider);
  }

  Future<void> remove(String id) async {
    await _ref.read(skipReasonsGatewayProvider).remove(id);
    _ref.invalidate(centerSkipReasonsProvider);
  }
}
