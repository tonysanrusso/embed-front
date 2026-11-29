import 'package:embed_shared/api/api_failure.dart';

import '../domain/model/settings_failure.dart';

/// Hace una llamada de los ajustes y traduce lo que falle a `SettingsFailure`. [reasons]
/// dice qué significa cada código del servidor en ese apartado.
Future<T> guardSettings<T>(
  Future<T> Function() action, {
  Map<String, SettingsFailureReason> reasons = const {},
}) async {
  try {
    return await action();
  } on ApiUnreachable {
    throw const SettingsFailure(SettingsFailureReason.unreachable);
  } on ApiRejection catch (rejection) {
    throw SettingsFailure(
      rejection.code == 'ERR-CTR-4031'
          ? SettingsFailureReason.centerSuspended
          : reasons[rejection.code] ?? SettingsFailureReason.unexpected,
    );
  } on ApiFailure {
    throw const SettingsFailure(SettingsFailureReason.unexpected);
  }
}
