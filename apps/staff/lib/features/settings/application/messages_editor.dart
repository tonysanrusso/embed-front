import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_messages.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final messagesEditorProvider = Provider<MessagesEditor>(MessagesEditor.new);

/// Cambia los textos de los mensajes a la clienta. Las operaciones lanzan
/// `SettingsFailure`.
class MessagesEditor {
  const MessagesEditor(this._ref);

  final Ref _ref;

  Future<void> save(
    MessageKind kind,
    MessageChannel channel,
    MessageText text,
  ) async {
    await _ref.read(messagesGatewayProvider).save(kind, channel, text.clean);
    _ref.invalidate(centerMessagesProvider);
  }

  /// Vuelve al texto que la plataforma propone.
  Future<void> reset(MessageKind kind, MessageChannel channel) async {
    await _ref.read(messagesGatewayProvider).reset(kind, channel);
    _ref.invalidate(centerMessagesProvider);
  }
}
