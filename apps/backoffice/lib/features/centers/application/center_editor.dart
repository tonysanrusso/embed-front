import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_data.dart';
import '../domain/model/center_detail.dart';
import '../domain/model/center_status.dart';
import '../domain/model/centers_failure.dart';
import 'centers_list_controller.dart';
import 'centers_ports.dart';

// No es autoDispose: quien lo usa puede dejar de mirar a mitad de guardar.
final centerEditorProvider = Provider<CenterEditor>(CenterEditor.new);

/// Lo que se le cambia a un centro desde el panel. Cada cambio deja al día lo que se está
/// viendo: el centro, y la lista de la que se viene. Lanzan `CentersFailure`.
class CenterEditor {
  const CenterEditor(this._ref);

  final Ref _ref;

  /// Guarda el nombre, el contacto, las fechas y las notas.
  Future<void> save(String centerId, CenterData data) async {
    await _ref.read(centerGatewayProvider).update(centerId, data);
    _centerChanged(centerId);
  }

  Future<void> changeStatus(String centerId, CenterStatus status) async {
    await _ref.read(centerGatewayProvider).changeStatus(centerId, status);
    _centerChanged(centerId);
  }

  Future<void> setModule(
    String centerId,
    CenterModule module, {
    required bool enabled,
  }) async {
    await _ref
        .read(centerGatewayProvider)
        .setModule(centerId, module, enabled: enabled);
    _ref.invalidate(centerDetailProvider(centerId));
  }

  Future<void> reissueInvitation(String centerId, String loginEmail) =>
      _ref.read(centerGatewayProvider).reissueInvitation(centerId, loginEmail);

  Future<void> changeLoginEmail(
    String centerId,
    String employeeId,
    String email,
  ) async {
    await _ref
        .read(centerGatewayProvider)
        .changeLoginEmail(centerId, employeeId, email);
    _ref.invalidate(centerAdministratorsProvider(centerId));
  }

  /// Lo elimina con todo lo suyo. Si ya no estaba —se eliminó en un intento anterior que
  /// tardó en responder—, está hecho. Si falla a medias, el centro queda bloqueado y con
  /// sus datos: se vuelve a pedir, para que se vea.
  Future<void> delete(String centerId, String tradeName) async {
    try {
      await _ref.read(centerGatewayProvider).delete(centerId, tradeName);
    } on CentersFailure catch (failure) {
      if (failure.reason != CentersFailureReason.centerGone) {
        _centerChanged(centerId);
        rethrow;
      }
    }
    await _ref.read(centersListControllerProvider.notifier).reload();
  }

  /// Ha cambiado algo que también sale en la lista.
  void _centerChanged(String centerId) {
    _ref.invalidate(centerDetailProvider(centerId));
    _ref.read(centersListControllerProvider.notifier).reload();
  }
}
