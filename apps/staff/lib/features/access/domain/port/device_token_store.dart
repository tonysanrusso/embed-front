/// Dónde guarda el dispositivo, cifrado, el token que lo vincula al centro.
abstract interface class DeviceTokenStore {
  /// El token guardado, o `null` si el dispositivo no está vinculado.
  Future<String?> read();

  Future<void> write(String deviceToken);

  Future<void> clear();
}
