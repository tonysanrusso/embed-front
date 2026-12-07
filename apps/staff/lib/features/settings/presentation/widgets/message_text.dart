import 'package:intl/intl.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/branch_contact.dart';
import '../../domain/model/center_messages.dart';
import '../../domain/model/center_rules.dart';

/// Cómo se llama un mensaje.
String messageKindName(AppLocalizations l10n, MessageKind kind) =>
    switch (kind) {
      MessageKind.appointmentReminder => l10n.messageKindReminder,
      MessageKind.rescheduleNotice => l10n.messageKindReschedule,
      MessageKind.receiptDelivery => l10n.messageKindReceipt,
      MessageKind.signedDocument => l10n.messageKindSigned,
    };

/// Cómo se llama un canal.
String messageChannelName(AppLocalizations l10n, MessageChannel channel) =>
    switch (channel) {
      MessageChannel.email => l10n.messageChannelEmail,
      MessageChannel.whatsapp => l10n.messageChannelWhatsapp,
    };

/// Cómo se le llama a un dato que se rellena solo.
String messageFieldName(AppLocalizations l10n, MessageField field) =>
    switch (field) {
      MessageField.clientFirstName => l10n.messageFieldFirstName,
      MessageField.clientFullName => l10n.messageFieldFullName,
      MessageField.date => l10n.messageFieldDate,
      MessageField.time => l10n.messageFieldTime,
      MessageField.services => l10n.messageFieldServices,
      MessageField.centerName => l10n.messageFieldCenter,
      MessageField.centerAddress => l10n.messageFieldAddress,
      MessageField.centerPhone => l10n.messageFieldPhone,
      MessageField.centerWhatsapp => l10n.messageFieldWhatsapp,
      MessageField.link => l10n.messageFieldLink,
    };

/// Cuándo sale un mensaje, en una línea. El recordatorio por correo depende de las reglas
/// del centro; mientras no se sepan ([rules] es `null`) no se dice la hora.
String messageWhen(
  AppLocalizations l10n,
  CenterMessage message,
  BookingRules? rules,
) => switch ((message.kind, message.channel)) {
  (MessageKind.appointmentReminder, MessageChannel.whatsapp) =>
    l10n.messageWhenReminderWhatsapp,
  (MessageKind.appointmentReminder, MessageChannel.email) =>
    rules == null
        ? l10n.messageWhenReminderEmail
        : rules.remindersEnabled
        ? l10n.messageWhenReminderEmailAt(clockText(rules.reminderMinute))
        : l10n.messageWhenReminderOff,
  (MessageKind.rescheduleNotice, MessageChannel.email) =>
    l10n.messageWhenReschedule,
  (MessageKind.rescheduleNotice, MessageChannel.whatsapp) =>
    l10n.messageWhenRescheduleWhatsapp,
  (MessageKind.receiptDelivery, MessageChannel.email) =>
    l10n.messageWhenReceipt,
  (MessageKind.receiptDelivery, MessageChannel.whatsapp) =>
    l10n.messageWhenReceiptWhatsapp,
  (MessageKind.signedDocument, _) => l10n.messageWhenSigned,
};

/// Con qué se rellena el ejemplo: una clienta y una cita inventadas, y lo que el centro
/// tiene puesto de verdad, para que lo que le falte se vea vacío. La fecha y la hora van
/// como las escribe el servidor al enviar.
Map<MessageField, String> messageSample(
  AppLocalizations l10n, {
  required MessageKind kind,
  required DateTime now,
  required String centerName,
  required BranchContact contact,
  required String? service,
}) {
  // Una cita es para mañana; una compra o una firma acaban de pasar.
  final moment = kind.aboutAppointment
      ? DateTime(now.year, now.month, now.day + 1, 16)
      : now;
  final client = l10n.messageSampleClient;
  return {
    MessageField.clientFirstName: client.split(' ').first,
    MessageField.clientFullName: client,
    MessageField.date: DateFormat('dd/MM/yyyy').format(moment),
    MessageField.time: clockText(moment.hour * 60 + moment.minute),
    MessageField.services: service ?? l10n.messageSampleService,
    MessageField.centerName: centerName,
    MessageField.centerAddress: contact.address ?? '',
    MessageField.centerPhone: contact.phone ?? '',
    MessageField.centerWhatsapp: contact.whatsapp ?? '',
    MessageField.link: l10n.messageSampleLink,
  };
}
