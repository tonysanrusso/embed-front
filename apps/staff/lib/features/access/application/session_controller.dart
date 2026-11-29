import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/access_failure.dart';
import '../domain/model/pin_roster.dart';
import '../domain/model/session_cut.dart';
import '../domain/model/session_employee.dart';
import '../domain/port/access_gateway.dart';
import 'access_ports.dart';
import 'session_state.dart';

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// El centro de este dispositivo y las personas que pueden entrar en él con PIN.
final pinRosterProvider = FutureProvider.autoDispose<PinRoster>(
  (ref) => ref.read(sessionControllerProvider.notifier).pinRoster(),
);

/// Lleva el acceso: vincular el dispositivo, abrir y bloquear la sesión, y reaccionar
/// cuando el servidor la corta.
///
/// Sus operaciones lanzan `AccessFailure`; la pantalla que las llama decide cómo decirlo.
class SessionController extends Notifier<SessionState> {
  String? _deviceToken;

  AccessGateway get _gateway => ref.read(accessGatewayProvider);

  @override
  SessionState build() {
    final cuts = ref
        .watch(accessGatewayProvider)
        .sessionCuts
        .listen(_onSessionCut);
    ref.onDispose(cuts.cancel);
    unawaited(_restore());
    return const SessionStarting();
  }

  /// Vincula el dispositivo con la cuenta de una administradora y abre su sesión.
  ///
  /// No hace nada si la persona abandona la identificación.
  Future<void> linkDevice(String deviceName) async {
    final identityToken = await ref.read(identityProviderProvider).signIn();
    if (identityToken == null) {
      return;
    }
    final deviceToken = await _gateway.linkDevice(
      identityToken: identityToken,
      deviceName: deviceName,
    );
    await ref.read(deviceTokenStoreProvider).write(deviceToken);
    _deviceToken = deviceToken;
    try {
      await _open(
        await _gateway.openAdministratorSession(
          identityToken: identityToken,
          deviceToken: deviceToken,
        ),
      );
    } on Object {
      // El dispositivo ya está vinculado aunque la sesión no se haya abierto.
      state = const PinRequired();
      rethrow;
    }
  }

  /// Abre la sesión de una administradora con su cuenta, sin PIN.
  Future<void> signInAsAdministrator() async {
    final identityToken = await ref.read(identityProviderProvider).signIn();
    if (identityToken == null) {
      return;
    }
    await _open(
      await _gateway.openAdministratorSession(
        identityToken: identityToken,
        deviceToken: _linkedDeviceToken,
      ),
    );
  }

  Future<PinRoster> pinRoster() =>
      _gateway.pinRoster(deviceToken: _linkedDeviceToken);

  Future<void> loginWithPin({
    required String employeeId,
    required String pin,
  }) async {
    await _open(
      await _gateway.loginWithPin(
        deviceToken: _linkedDeviceToken,
        employeeId: employeeId,
        pin: pin,
      ),
    );
  }

  /// Pone o cambia el PIN de quien tiene la sesión. Sin PIN, [currentPin] es `null`; al
  /// ponérselo, la sesión pasa a decir que lo tiene.
  Future<void> changeOwnPin({
    required String? currentPin,
    required String newPin,
  }) async {
    await _gateway.changeOwnPin(currentPin: currentPin, newPin: newPin);
    final current = state;
    if (current is SessionOpen && !current.employee.hasPin) {
      state = SessionOpen(
        employee: current.employee.withPin(),
        center: current.center,
      );
    }
  }

  /// Vuelve a leer el centro: sus datos han cambiado desde Ajustes. Si no se puede, se
  /// queda como estaba; al entrar la próxima vez se lee de nuevo.
  Future<void> refreshCenter() async {
    try {
      final center = await _gateway.ownCenter();
      final current = state;
      if (current is SessionOpen) {
        state = SessionOpen(employee: current.employee, center: center);
      }
    } on AccessFailure {
      return;
    }
  }

  /// Bloquea la sesión: a mano o por inactividad. Quien la tenía puede retomarla.
  void lock() {
    final current = state;
    if (current is! SessionOpen) {
      return;
    }
    _gateway.closeSession();
    state = PinRequired(suspended: current.employee, center: current.center);
  }

  /// Vuelve a intentarlo desde la pantalla de centro bloqueado.
  void retryAfterBlock() {
    state = _deviceToken == null ? const DeviceUnlinked() : const PinRequired();
  }

  /// Vuelve a comprobar la versión, tras actualizar la app.
  Future<void> retryAfterUpdate() => _restore();

  String get _linkedDeviceToken {
    final token = _deviceToken;
    if (token == null) {
      throw StateError('El dispositivo no está vinculado');
    }
    return token;
  }

  Future<void> _restore() async {
    if (await _needsUpdate()) {
      state = const UpdateRequired();
      return;
    }
    try {
      _deviceToken = await ref.read(deviceTokenStoreProvider).read();
    } on Object {
      // Un almacén ilegible equivale a un dispositivo sin vincular.
      _deviceToken = null;
    }
    state = _deviceToken == null ? const DeviceUnlinked() : const PinRequired();
  }

  /// La app instalada es anterior a la mínima que el servidor admite.
  ///
  /// Si no se puede preguntar al servidor no se bloquea la app por ello: lo que haga
  /// después ya dirá que no hay conexión.
  Future<bool> _needsUpdate() async {
    try {
      final installed = await ref.read(installedAppProvider).version();
      return installed < await _gateway.minSupportedVersion();
    } on AccessFailure {
      return false;
    }
  }

  Future<void> _open(SessionEmployee employee) async {
    try {
      final center = await _gateway.ownCenter();
      state = SessionOpen(employee: employee, center: center);
    } on Object {
      _gateway.closeSession();
      rethrow;
    }
  }

  Future<void> _onSessionCut(SessionCut cut) async {
    switch (cut) {
      case SessionCut.deviceUnlinked:
        _gateway.closeSession();
        _deviceToken = null;
        await ref.read(deviceTokenStoreProvider).clear();
        state = const DeviceUnlinked(unlinkedByCenter: true);
      case SessionCut.centerBlocked:
        _gateway.closeSession();
        state = const CenterBlocked();
      case SessionCut.employeeChanged || SessionCut.expired:
        // Fuera de una sesión abierta estos códigos son de un intento de entrar, y los
        // cuenta la pantalla que lo hizo.
        if (state is SessionOpen) {
          _gateway.closeSession();
          state = PinRequired(reason: cut);
        }
    }
  }
}
