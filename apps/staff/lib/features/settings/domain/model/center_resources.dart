/// Lo que un servicio puede ocupar además de a quien atiende.
enum ResourceKind {
  /// Donde se atiende: una cabina, un sillón, un consultorio.
  room,

  /// Lo que se comparte: el láser, la camilla.
  equipment,
}

/// Un espacio o una máquina en uso del centro.
class CenterResource {
  const CenterResource({
    required this.id,
    required this.kind,
    required this.name,
  });

  final String id;
  final ResourceKind kind;
  final String name;
}

/// Un rato en el que un espacio o una máquina no se puede usar, tal como se apunta. Las
/// horas son las del reloj de la sede.
class ResourceBlockData {
  const ResourceBlockData({
    required this.kind,
    required this.resourceId,
    required this.from,
    required this.to,
    this.reason,
  });

  final ResourceKind kind;
  final String resourceId;
  final DateTime from;
  final DateTime to;
  final String? reason;

  /// Acaba después de empezar.
  bool get valid => to.isAfter(from);
}

/// Un bloqueo ya apuntado.
class ResourceBlock {
  const ResourceBlock({required this.id, required this.data});

  final String id;
  final ResourceBlockData data;
}

/// Los bloqueos que no han acabado todavía, del más cercano al más lejano.
class ResourceBlocks {
  const ResourceBlocks({required this.today, required this.upcoming});

  /// El día de hoy en la sede.
  final DateTime today;
  final List<ResourceBlock> upcoming;
}

/// Los espacios y las máquinas en uso del centro, en su orden.
class CenterResources {
  const CenterResources({required this.rooms, required this.equipment});

  final List<CenterResource> rooms;
  final List<CenterResource> equipment;

  List<CenterResource> of(ResourceKind kind) =>
      kind == ResourceKind.room ? rooms : equipment;
}
