import 'package:embed_staff/features/access/application/access_ports.dart';
import 'package:embed_staff/features/access/application/session_controller.dart';
import 'package:embed_staff/features/access/application/session_state.dart';
import 'package:embed_staff/features/access/domain/model/access_failure.dart';
import 'package:embed_staff/features/access/domain/model/app_version.dart';
import 'package:embed_staff/features/access/domain/model/own_center.dart';
import 'package:embed_staff/features/access/domain/model/session_cut.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embed_shared/api/no_retry.dart';

import 'support/access_fakes.dart';

void main() {
  late FakeAccessGateway gateway;
  late FakeIdentityProvider identity;
  late MemoryDeviceTokenStore store;
  late ProviderContainer container;

  /// Arranca el acceso con el dispositivo vinculado o sin vincular y espera a que decida
  /// la primera pantalla.
  Future<SessionController> start({
    String? deviceToken,
    void Function(FakeAccessGateway gateway)? server,
  }) async {
    gateway = FakeAccessGateway();
    server?.call(gateway);
    identity = FakeIdentityProvider();
    store = MemoryDeviceTokenStore(deviceToken);
    container = ProviderContainer(
      retry: noRetry,
      overrides: [
        accessGatewayProvider.overrideWithValue(gateway),
        identityProviderProvider.overrideWithValue(identity),
        deviceTokenStoreProvider.overrideWithValue(store),
        installedAppProvider.overrideWithValue(FakeInstalledApp()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sessionControllerProvider, (_, _) {});
    await pumpEventQueue();
    return container.read(sessionControllerProvider.notifier);
  }

  SessionState state() => container.read(sessionControllerProvider);

  test(
    'una app más antigua que la mínima del servidor pide actualizarse',
    () async {
      final controller = await start(
        deviceToken: 'token',
        server: (gateway) => gateway.minVersion = const AppVersion(1, 4, 0),
      );
      expect(state(), isA<UpdateRequired>());

      // El servidor vuelve a admitir esta versión: al comprobar de nuevo, se sigue.
      gateway.minVersion = const AppVersion(1, 0, 0);
      await controller.retryAfterUpdate();
      expect(state(), isA<PinRequired>());
    },
  );

  test(
    'si no se puede preguntar la versión, la app no se bloquea por ello',
    () async {
      await start(
        deviceToken: 'token',
        server: (gateway) => gateway.versionUnreachable = true,
      );

      expect(state(), isA<PinRequired>());
    },
  );

  test('un dispositivo sin token arranca sin vincular', () async {
    await start();

    expect(state(), isA<DeviceUnlinked>());
  });

  test('un dispositivo con token arranca en la pantalla de PIN', () async {
    await start(deviceToken: 'token');

    expect(state(), isA<PinRequired>());
  });

  test(
    'vincular guarda el token y abre la sesión de la administradora',
    () async {
      final controller = await start();

      await controller.linkDevice('Tablet de recepción');

      expect(gateway.linkedNames, ['Tablet de recepción']);
      expect(store.token, 'token-de-Tablet de recepción');
      expect(
        state(),
        isA<SessionOpen>().having((s) => s.employee.id, 'employee', 'valeria'),
      );
    },
  );

  test(
    'si la administradora abandona la identificación no se vincula nada',
    () async {
      final controller = await start();
      identity.token = null;

      await controller.linkDevice('Tablet de recepción');

      expect(gateway.linkedNames, isEmpty);
      expect(store.token, isNull);
      expect(state(), isA<DeviceUnlinked>());
    },
  );

  test('entrar con PIN abre la sesión con su centro', () async {
    final controller = await start(deviceToken: 'token');

    await controller.loginWithPin(employeeId: 'rosa', pin: '1357');

    expect(
      state(),
      isA<SessionOpen>()
          .having((s) => s.employee.id, 'employee', 'rosa')
          .having((s) => s.center.tradeName, 'center', 'Estética Lumière'),
    );
  });

  test(
    'si cambian los datos del centro, la sesión los vuelve a leer',
    () async {
      final controller = await start(deviceToken: 'token');
      await controller.loginWithPin(employeeId: 'rosa', pin: '1357');
      gateway.center = const OwnCenter(
        tradeName: 'Lumière Miraflores',
        phonePrefix: '+51',
        currency: 'PEN',
        suspended: false,
        sessionLockMinutes: 3,
        lockOnScreenOff: true,
        clientTerm: ClientTerm(
          singular: 'paciente',
          plural: 'pacientes',
          feminine: false,
        ),
        clinicalRecord: true,
        clinicalPhotos: false,
      );

      await controller.refreshCenter();

      expect(
        state(),
        isA<SessionOpen>()
            .having((s) => s.employee.id, 'employee', 'rosa')
            .having((s) => s.center.tradeName, 'center', 'Lumière Miraflores'),
      );
    },
  );

  test('un PIN incorrecto no abre la sesión', () async {
    final controller = await start(deviceToken: 'token');

    await expectLater(
      controller.loginWithPin(employeeId: 'rosa', pin: '0000'),
      throwsA(
        isA<AccessFailure>().having(
          (f) => f.reason,
          'reason',
          AccessFailureReason.wrongPin,
        ),
      ),
    );

    expect(state(), isA<PinRequired>());
  });

  test('bloquear cierra la sesión y recuerda quién la tenía', () async {
    final controller = await start(deviceToken: 'token');
    await controller.loginWithPin(employeeId: 'rosa', pin: '1357');

    controller.lock();

    expect(gateway.sessionOpen, isFalse);
    expect(
      state(),
      isA<PinRequired>()
          .having((s) => s.suspended?.id, 'suspended', 'rosa')
          .having((s) => s.reason, 'reason', isNull),
    );
  });

  test('si el centro desvincula el dispositivo, se borra su token', () async {
    final controller = await start(deviceToken: 'token');
    await controller.loginWithPin(employeeId: 'rosa', pin: '1357');

    gateway.cut(SessionCut.deviceUnlinked);
    await pumpEventQueue();

    expect(store.token, isNull);
    expect(gateway.sessionOpen, isFalse);
    expect(
      state(),
      isA<DeviceUnlinked>().having((s) => s.unlinkedByCenter, 'byCenter', true),
    );
  });

  test('una sesión caducada vuelve al PIN sin nadie a quien retomar', () async {
    final controller = await start(deviceToken: 'token');
    await controller.loginWithPin(employeeId: 'rosa', pin: '1357');

    gateway.cut(SessionCut.expired);
    await pumpEventQueue();

    expect(
      state(),
      isA<PinRequired>()
          .having((s) => s.suspended, 'suspended', isNull)
          .having((s) => s.reason, 'reason', SessionCut.expired),
    );
  });

  test(
    'sin sesión abierta, un token rechazado no cambia de pantalla',
    () async {
      await start(deviceToken: 'token');

      gateway.cut(SessionCut.expired);
      await pumpEventQueue();

      expect(
        state(),
        isA<PinRequired>().having((s) => s.reason, 'reason', isNull),
      );
    },
  );

  test(
    'un centro bloqueado deja solo su pantalla, y se puede reintentar',
    () async {
      final controller = await start(deviceToken: 'token');
      await controller.loginWithPin(employeeId: 'rosa', pin: '1357');

      gateway.cut(SessionCut.centerBlocked);
      await pumpEventQueue();
      expect(state(), isA<CenterBlocked>());

      controller.retryAfterBlock();
      expect(state(), isA<PinRequired>());
    },
  );
}
