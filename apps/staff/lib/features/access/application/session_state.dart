import '../domain/model/own_center.dart';
import '../domain/model/session_cut.dart';
import '../domain/model/session_employee.dart';

/// En qué punto del acceso está el dispositivo. Decide qué pantalla se ve.
sealed class SessionState {
  const SessionState();
}

/// Arrancando: aún no se sabe si el dispositivo está vinculado.
final class SessionStarting extends SessionState {
  const SessionStarting();
}

/// La app instalada es anterior a la mínima que el servidor admite: hay que actualizarla.
final class UpdateRequired extends SessionState {
  const UpdateRequired();
}

/// El dispositivo no está vinculado a ningún centro.
final class DeviceUnlinked extends SessionState {
  const DeviceUnlinked({this.unlinkedByCenter = false});

  /// Estaba vinculado y el centro lo ha desvinculado.
  final bool unlinkedByCenter;
}

/// Dispositivo vinculado, a la espera de que alguien entre con su PIN.
final class PinRequired extends SessionState {
  const PinRequired({this.suspended, this.center, this.reason});

  /// Quien tenía la sesión cuando se bloqueó por inactividad. Si entra la misma persona,
  /// vuelve a la pantalla en la que estaba.
  final SessionEmployee? suspended;

  /// El centro de la sesión bloqueada, para seguir mostrando su nombre.
  final OwnCenter? center;

  /// Por qué el servidor cerró la sesión anterior, si fue él.
  final SessionCut? reason;
}

/// Hay una sesión abierta.
final class SessionOpen extends SessionState {
  const SessionOpen({required this.employee, required this.center});

  final SessionEmployee employee;
  final OwnCenter center;
}

/// El centro está bloqueado: no se puede usar la app.
final class CenterBlocked extends SessionState {
  const CenterBlocked();
}
