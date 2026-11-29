import '../model/center_messages.dart';

/// Los textos de los mensajes a la clienta. Las operaciones lanzan `SettingsFailure`.
abstract interface class MessagesGateway {
  /// Un texto por cada mensaje y canal que de verdad se envía.
  Future<List<CenterMessage>> messages();

  /// Guarda el texto del centro para ese mensaje.
  Future<void> save(MessageKind kind, MessageChannel channel, MessageText text);

  /// Deja el texto del centro y vuelve al que la plataforma propone.
  Future<void> reset(MessageKind kind, MessageChannel channel);
}
