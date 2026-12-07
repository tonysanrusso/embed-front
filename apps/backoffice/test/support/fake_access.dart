import 'dart:async';

import 'package:embed_backoffice/features/access/domain/model/access_failure.dart';
import 'package:embed_backoffice/features/access/domain/model/panel_user.dart';
import 'package:embed_backoffice/features/access/domain/port/identity_provider.dart';
import 'package:embed_backoffice/features/access/domain/port/session_gateway.dart';

/// El gestor de identidades: da el token que se le pone, ninguno (se cerró la ventana) o
/// falla.
class FakeIdentityProvider implements IdentityProvider {
  String? token = 'token-de-identidad';
  bool fails = false;

  @override
  Future<String?> signIn() async {
    if (fails) {
      throw const AccessFailure(AccessFailureReason.identityFailed);
    }
    return token;
  }
}

/// La sesión del panel, en memoria.
class FakeSessionGateway implements SessionGateway {
  PanelUser user = const PanelUser(
    id: 'marta',
    fullName: 'Marta Salas',
    superadmin: true,
  );

  /// Por qué no se abre la sesión.
  AccessFailure? failure;

  final opened = <String>[];
  int closed = 0;
  final _expired = StreamController<void>.broadcast();

  /// El servidor dice que el token de acceso ya no vale.
  void expire() => _expired.add(null);

  @override
  Future<PanelUser> open(String identityToken) async {
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    opened.add(identityToken);
    return user;
  }

  @override
  void close() => closed++;

  @override
  Stream<void> get expired => _expired.stream;
}
