import '../model/center_administrator.dart';
import '../model/center_data.dart';
import '../model/center_deletion_preview.dart';
import '../model/center_detail.dart';
import '../model/center_status.dart';
import '../model/center_usage.dart';

/// Un centro por dentro. Las operaciones lanzan `CentersFailure`.
abstract interface class CenterGateway {
  Future<CenterDetail> detail(String centerId);

  /// Guarda lo que el panel lleva del centro: nombre, contacto, fechas y notas.
  Future<void> update(String centerId, CenterData data);

  /// Solo superadmin. El estado cambia siempre a mano.
  Future<void> changeStatus(String centerId, CenterStatus status);

  /// Solo superadmin. Enciende o apaga un módulo.
  Future<void> setModule(
    String centerId,
    CenterModule module, {
    required bool enabled,
  });

  Future<CenterUsage> usage(String centerId);

  /// Cómo se llama cada tipo de centro de la plataforma, por su código.
  Future<Map<String, String>> centerTypeNames();

  /// Quién entra a administrarlo, por nombre.
  Future<List<CenterAdministrator>> administrators(String centerId);

  /// Solo superadmin. Le vuelve a llegar el correo para poner su contraseña.
  Future<void> reissueInvitation(String centerId, String loginEmail);

  /// Solo superadmin. Pasa a entrar con ese correo, y ahí le llega la invitación.
  Future<void> changeLoginEmail(
    String centerId,
    String employeeId,
    String email,
  );

  /// Solo superadmin. Lo que se borraría al eliminarlo.
  Future<CenterDeletionPreview> deletionPreview(String centerId);

  /// Solo superadmin. Lo elimina con todo lo suyo; [tradeName] es su nombre, escrito por
  /// quien lo elimina. No se puede deshacer.
  Future<void> delete(String centerId, String tradeName);
}
