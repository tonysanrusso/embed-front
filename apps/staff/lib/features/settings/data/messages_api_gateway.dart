import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/center_messages.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/messages_gateway.dart';
import 'settings_guard.dart';

/// Los textos de los mensajes a la clienta, contra la API de la app.
class MessagesApiGateway implements MessagesGateway {
  const MessagesApiGateway(this._client);

  final ApiClient _client;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-MSG-4221': SettingsFailureReason.invalid,
  };

  static MessageKind _kind(dto.MessageKind kind) => switch (kind) {
    dto.MessageKind.APPOINTMENT_REMINDER => MessageKind.appointmentReminder,
    dto.MessageKind.RESCHEDULE_NOTICE => MessageKind.rescheduleNotice,
    dto.MessageKind.RECEIPT_DELIVERY => MessageKind.receiptDelivery,
    dto.MessageKind.SIGNED_DOCUMENT => MessageKind.signedDocument,
  };

  static dto.MessageKind _kindDto(MessageKind kind) => switch (kind) {
    MessageKind.appointmentReminder => dto.MessageKind.APPOINTMENT_REMINDER,
    MessageKind.rescheduleNotice => dto.MessageKind.RESCHEDULE_NOTICE,
    MessageKind.receiptDelivery => dto.MessageKind.RECEIPT_DELIVERY,
    MessageKind.signedDocument => dto.MessageKind.SIGNED_DOCUMENT,
  };

  static dto.MessageChannel _channelDto(MessageChannel channel) =>
      switch (channel) {
        MessageChannel.email => dto.MessageChannel.EMAIL,
        MessageChannel.whatsapp => dto.MessageChannel.WHATSAPP,
      };

  @override
  Future<List<CenterMessage>> messages() => guardSettings(() async {
    final templates = await _client.send(
      (api) => api.getAppMessagesApi().listMessageTemplates(),
    );
    return [
      for (final template in templates)
        CenterMessage(
          kind: _kind(template.kind),
          channel: switch (template.channel) {
            dto.MessageChannel.EMAIL => MessageChannel.email,
            dto.MessageChannel.WHATSAPP => MessageChannel.whatsapp,
          },
          text: MessageText(
            subject: template.subject ?? '',
            body: template.body,
          ),
          custom: template.custom,
        ),
    ];
  });

  @override
  Future<void> save(
    MessageKind kind,
    MessageChannel channel,
    MessageText text,
  ) => guardSettings(() async {
    await _client.send(
      (api) => api.getAppMessagesApi().updateMessageTemplate(
        kind: _kindDto(kind),
        channel: _channelDto(channel),
        messageTemplateRequest: dto.MessageTemplateRequest(
          // Un WhatsApp no lleva asunto, y el servidor no admite uno vacío.
          subject: channel == MessageChannel.email ? text.subject : null,
          body: text.body,
        ),
      ),
    );
  }, reasons: _reasons);

  @override
  Future<void> reset(MessageKind kind, MessageChannel channel) =>
      guardSettings(() async {
        await _client.send(
          (api) => api.getAppMessagesApi().resetMessageTemplate(
            kind: _kindDto(kind),
            channel: _channelDto(channel),
          ),
        );
      }, reasons: _reasons);
}
