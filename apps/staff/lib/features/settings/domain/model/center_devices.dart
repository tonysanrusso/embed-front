/// Qué es un dispositivo vinculado: la app en una tablet o un navegador de ordenador.
enum DeviceKind { tablet, web }

/// Un dispositivo que un administrador vinculó al centro.
class CenterDevice {
  const CenterDevice({
    required this.id,
    required this.name,
    required this.kind,
    required this.linkedAt,
    required this.lastUsedAt,
    required this.unlinkedAt,
    required this.linked,
    required this.current,
  });

  final String id;

  /// El nombre que se le puso al vincularlo: «Tablet de recepción».
  final String name;
  final DeviceKind kind;
  final DateTime linkedAt;

  /// Con una precisión de pocos minutos.
  final DateTime? lastUsedAt;

  /// Cuándo perdió el acceso, si lo ha perdido.
  final DateTime? unlinkedAt;

  /// Tiene acceso: desde él se puede entrar con un PIN.
  final bool linked;

  /// Es el dispositivo desde el que se está mirando.
  final bool current;
}

/// Los dispositivos del centro, separados por si tienen acceso.
class CenterDevices {
  const CenterDevices(this.all);

  final List<CenterDevice> all;

  /// Los que tienen acceso: primero el que se está usando y después los de uso más
  /// reciente, que son los que se reconocen antes.
  List<CenterDevice> get linked {
    final devices = [
      for (final device in all)
        if (device.linked) device,
    ];
    DateTime used(CenterDevice device) => device.lastUsedAt ?? device.linkedAt;
    devices.sort((a, b) {
      if (a.current != b.current) {
        return a.current ? -1 : 1;
      }
      return used(b).compareTo(used(a));
    });
    return devices;
  }

  /// Los que ya no lo tienen, del que lo perdió más recientemente al más antiguo.
  List<CenterDevice> get unlinked {
    final devices = [
      for (final device in all)
        if (!device.linked) device,
    ];
    DateTime since(CenterDevice device) => device.unlinkedAt ?? device.linkedAt;
    devices.sort((a, b) => since(b).compareTo(since(a)));
    return devices;
  }
}
