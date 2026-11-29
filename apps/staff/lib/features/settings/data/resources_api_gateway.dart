import 'dart:math' as math;

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../../../core/api/branch_directory.dart';
import '../domain/model/center_resources.dart';
import '../domain/model/list_order.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/resources_gateway.dart';
import 'settings_guard.dart';

/// Lo que hace falta de un espacio o de una máquina para volver a guardarlo.
typedef _Stored = ({
  String id,
  String name,
  String? color,
  int sortOrder,
  bool active,
});

/// Los espacios y las máquinas, contra la API de la app.
class ResourcesApiGateway implements ResourcesGateway {
  const ResourcesApiGateway(this._client, this._branches);

  final ApiClient _client;
  final BranchDirectory _branches;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-RES-409': SettingsFailureReason.resourceNameTaken,
    'ERR-RES-4222': SettingsFailureReason.resourceInUse,
    'ERR-RES-4221': SettingsFailureReason.invalid,
  };

  @override
  Future<CenterResources> resources() => guardSettings(() async {
    final rooms = await _all(ResourceKind.room);
    final equipment = await _all(ResourceKind.equipment);
    List<CenterResource> inUse(ResourceKind kind, List<_Stored> all) => [
      for (final resource in all)
        if (resource.active)
          CenterResource(id: resource.id, kind: kind, name: resource.name),
    ];
    return CenterResources(
      rooms: inUse(ResourceKind.room, rooms),
      equipment: inUse(ResourceKind.equipment, equipment),
    );
  });

  @override
  Future<void> add(ResourceKind kind, String name) => guardSettings(() async {
    final all = await _all(kind);
    // Lo que se quitó conserva su nombre: añadirlo otra vez es volver a usarlo.
    final retired = all
        .where((resource) => !resource.active)
        .where((resource) => resource.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    if (retired != null) {
      await _put(kind, retired, name: name, active: true);
      return;
    }
    final last = all.fold(
      0,
      (top, resource) => math.max(top, resource.sortOrder),
    );
    final order = math.min(last + 1, 999);
    await _client.send(
      (api) => kind == ResourceKind.room
          ? api.getAppResourcesApi().createRoom(
              roomRequest: dto.RoomRequest(name: name, sortOrder: order),
            )
          : api.getAppResourcesApi().createEquipment(
              equipmentRequest: dto.EquipmentRequest(
                name: name,
                sortOrder: order,
              ),
            ),
    );
  }, reasons: _reasons);

  @override
  Future<void> rename(ResourceKind kind, String id, String name) =>
      guardSettings(
        () async => _put(kind, await _one(kind, id), name: name, active: true),
        reasons: _reasons,
      );

  @override
  Future<void> move(ResourceKind kind, String id, int step) =>
      guardSettings(() async {
        final used = [
          for (final resource in await _all(kind))
            if (resource.active) resource,
        ];
        final next = moved(
          used,
          used.indexWhere((resource) => resource.id == id),
          step,
        );
        // Cada uno a su puesto: solo se guardan los que cambian.
        for (final (index, resource) in next.indexed) {
          if (resource.sortOrder != index + 1) {
            await _put(
              kind,
              resource,
              name: resource.name,
              active: true,
              sortOrder: index + 1,
            );
          }
        }
      }, reasons: _reasons);

  @override
  Future<void> remove(ResourceKind kind, String id) => guardSettings(() async {
    final resource = await _one(kind, id);
    await _put(kind, resource, name: resource.name, active: false);
  }, reasons: _reasons);

  @override
  Future<ResourceBlocks> blocks() => guardSettings(() async {
    final branch = await _branches.main();
    final now = DateTime.now().toUtc();
    final found = await _client.send(
      (api) => api.getAppResourcesApi().listResourceBlocks(
        from: now,
        to: now.add(const Duration(days: 365)),
      ),
    );
    final here = branch.now();
    return ResourceBlocks(
      today: DateTime(here.year, here.month, here.day),
      upcoming: [
        for (final block in found)
          ResourceBlock(
            id: block.id,
            data: ResourceBlockData(
              kind: block.resourceType == dto.ResourceType.ROOM
                  ? ResourceKind.room
                  : ResourceKind.equipment,
              resourceId: block.resourceId,
              from: branch.wallClock(block.startsAt),
              to: branch.wallClock(block.endsAt),
              reason: block.reason,
            ),
          ),
      ],
    );
  });

  @override
  Future<void> block(ResourceBlockData data) => guardSettings(() async {
    final branch = await _branches.main();
    await _client.send(
      (api) => api.getAppResourcesApi().createResourceBlock(
        resourceBlockCreateRequest: dto.ResourceBlockCreateRequest(
          resourceType: data.kind == ResourceKind.room
              ? dto.ResourceType.ROOM
              : dto.ResourceType.EQUIPMENT,
          resourceId: data.resourceId,
          startsAt: branch.instantOf(data.from),
          endsAt: branch.instantOf(data.to),
          reason: data.reason,
        ),
      ),
    );
  }, reasons: _reasons);

  @override
  Future<void> unblock(String id) => guardSettings(
    () => _client.send(
      (api) => api.getAppResourcesApi().deleteResourceBlock(id: id),
    ),
  );

  /// Todos, los que están en uso y los que se quitaron.
  Future<List<_Stored>> _all(ResourceKind kind) async {
    if (kind == ResourceKind.room) {
      final rooms = await _client.send(
        (api) => api.getAppResourcesApi().listRooms(),
      );
      return [
        for (final room in rooms)
          (
            id: room.id,
            name: room.name,
            color: room.color,
            sortOrder: room.sortOrder,
            active: room.active,
          ),
      ];
    }
    final equipment = await _client.send(
      (api) => api.getAppResourcesApi().listEquipment(),
    );
    return [
      for (final item in equipment)
        (
          id: item.id,
          name: item.name,
          color: null,
          sortOrder: item.sortOrder,
          active: item.active,
        ),
    ];
  }

  Future<_Stored> _one(ResourceKind kind, String id) async =>
      (await _all(kind)).firstWhere((resource) => resource.id == id);

  /// Se guarda entero: lo que no cambia se reenvía como está.
  Future<void> _put(
    ResourceKind kind,
    _Stored resource, {
    required String name,
    required bool active,
    int? sortOrder,
  }) => _client.send(
    (api) => kind == ResourceKind.room
        ? api.getAppResourcesApi().updateRoom(
            id: resource.id,
            roomRequest: dto.RoomRequest(
              name: name,
              color: resource.color,
              sortOrder: sortOrder ?? resource.sortOrder,
              active: active,
            ),
          )
        : api.getAppResourcesApi().updateEquipment(
            id: resource.id,
            equipmentRequest: dto.EquipmentRequest(
              name: name,
              sortOrder: sortOrder ?? resource.sortOrder,
              active: active,
            ),
          ),
  );
}
