import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/port/device_token_store.dart';

/// Guarda el token del dispositivo en el almacén cifrado de la plataforma (el almacén de
/// claves de Android; en la web, cifrado con una clave del navegador).
class SecureDeviceTokenStore implements DeviceTokenStore {
  const SecureDeviceTokenStore();

  static const _key = 'embed.device_token';
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String deviceToken) =>
      _storage.write(key: _key, value: deviceToken);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
