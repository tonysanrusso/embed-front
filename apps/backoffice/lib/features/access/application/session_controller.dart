import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/access_failure.dart';
import '../domain/model/panel_user.dart';
import 'access_ports.dart';

/// En qué está la sesión del panel.
sealed class SessionState {
  const SessionState();
}

/// Nadie ha entrado. [failure] dice por qué no salió el último intento, y [expired], que
/// la sesión que había ha caducado.
final class SignedOut extends SessionState {
  const SignedOut({this.failure, this.expired = false});

  final AccessFailure? failure;
  final bool expired;
}

/// Se está entrando: la persona se identifica y se abre su sesión.
final class SigningIn extends SessionState {
  const SigningIn();
}

final class SignedIn extends SessionState {
  const SignedIn(this.user);

  final PanelUser user;
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Lleva la sesión del panel: entrar, salir, y enterarse de que ha caducado.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    final gateway = ref.watch(sessionGatewayProvider);
    final expirations = gateway.expired.listen((_) {
      if (state is SignedIn) {
        gateway.close();
        state = const SignedOut(expired: true);
      }
    });
    ref.onDispose(expirations.cancel);
    return const SignedOut();
  }

  Future<void> signIn() async {
    state = const SigningIn();
    try {
      final token = await ref.read(identityProviderProvider).signIn();
      if (token == null) {
        // Ha cerrado la ventana sin identificarse: no es un fallo.
        state = const SignedOut();
        return;
      }
      state = SignedIn(await ref.read(sessionGatewayProvider).open(token));
    } on AccessFailure catch (failure) {
      state = SignedOut(failure: failure);
    }
  }

  void signOut() {
    ref.read(sessionGatewayProvider).close();
    state = const SignedOut();
  }
}
