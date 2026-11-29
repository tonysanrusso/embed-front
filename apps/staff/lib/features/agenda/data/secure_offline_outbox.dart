import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/model/offline_action.dart';
import '../domain/port/offline_outbox.dart';

/// Lo apuntado sin conexión, en el almacén cifrado de la plataforma (el almacén de claves
/// de Android): puede llevar el PIN con el que se inició un servicio.
class SecureOfflineOutbox implements OfflineOutbox {
  const SecureOfflineOutbox();

  static const _key = 'embed.offline_outbox';
  static const _storage = FlutterSecureStorage();

  @override
  Future<List<OfflineAction>> read() async {
    final stored = await _storage.read(key: _key);
    if (stored == null) {
      return const [];
    }
    return [
      for (final item
          in (jsonDecode(stored) as List).cast<Map<String, dynamic>>())
        OfflineAction(
          id: item['id'] as String,
          kind: OfflineActionKind.values.byName(item['kind'] as String),
          appointmentId: item['appointmentId'] as String,
          lineId: item['lineId'] as String?,
          at: DateTime.parse(item['at'] as String),
          about: item['about'] as String,
          pin: item['pin'] as String?,
          alertsAcknowledged: item['alertsAcknowledged'] as bool,
        ),
    ];
  }

  @override
  Future<void> write(List<OfflineAction> actions) => actions.isEmpty
      ? _storage.delete(key: _key)
      : _storage.write(
          key: _key,
          value: jsonEncode([
            for (final action in actions)
              {
                'id': action.id,
                'kind': action.kind.name,
                'appointmentId': action.appointmentId,
                'lineId': action.lineId,
                'at': action.at.toUtc().toIso8601String(),
                'about': action.about,
                'pin': action.pin,
                'alertsAcknowledged': action.alertsAcknowledged,
              },
          ]),
        );
}
