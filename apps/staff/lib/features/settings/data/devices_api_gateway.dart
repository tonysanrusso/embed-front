import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/center_devices.dart';
import '../domain/model/screen_lock.dart';
import '../domain/port/devices_gateway.dart';
import 'settings_guard.dart';

/// Los dispositivos vinculados al centro, contra la API de la app.
class DevicesApiGateway implements DevicesGateway {
  const DevicesApiGateway(this._client);

  final ApiClient _client;

  @override
  Future<CenterDevices> devices() => guardSettings(() async {
    final devices = await _client.send(
      (api) => api.getAppDevicesApi().listDevices(),
    );
    return CenterDevices([
      for (final device in devices)
        CenterDevice(
          id: device.id,
          name: device.name,
          kind: switch (device.type) {
            dto.DeviceType.TABLET => DeviceKind.tablet,
            dto.DeviceType.WEB => DeviceKind.web,
          },
          // Se enseñan en la hora de quien mira.
          linkedAt: device.linkedAt.toLocal(),
          lastUsedAt: device.lastUsedAt?.toLocal(),
          unlinkedAt: device.unlinkedAt?.toLocal(),
          linked: device.status == dto.DeviceStatus.LINKED,
          current: device.currentDevice,
        ),
    ]);
  });

  @override
  Future<void> saveScreenLock(ScreenLock lock) => guardSettings(
    () => _client.send(
      (api) => api.getAppCenterApi().updateScreenLock(
        screenLockRequest: dto.ScreenLockRequest(
          sessionLockMinutes: lock.minutes,
          lockOnScreenOff: lock.onScreenOff,
        ),
      ),
    ),
  );

  @override
  Future<void> unlink(String id) => guardSettings(
    () => _client.send((api) => api.getAppDevicesApi().unlinkDevice(id: id)),
  );
}
