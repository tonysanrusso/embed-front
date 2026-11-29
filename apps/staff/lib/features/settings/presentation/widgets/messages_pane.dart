import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/unsaved_changes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/center_messages.dart';
import 'message_form.dart';
import 'message_text.dart';
import 'settings_card.dart';

/// El apartado «Mensajes»: lo que el centro le escribe a la clienta, por mensaje y por
/// canal, con cuándo sale cada uno; de cada uno se abre su ficha para cambiarle el texto.
/// Solo están los que de verdad se envían.
class MessagesPane extends ConsumerStatefulWidget {
  const MessagesPane({super.key});

  @override
  ConsumerState<MessagesPane> createState() => _MessagesPaneState();
}

class _MessagesPaneState extends ConsumerState<MessagesPane> {
  /// El mensaje cuya ficha está abierta.
  (MessageKind, MessageChannel)? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final loaded = ref.watch(centerMessagesProvider);
    // La hora del recordatorio la ponen las reglas; sin ellas la lista no la dice.
    final rules = ref.watch(bookingRulesProvider).value;
    final open = _open;
    final opened = open == null || !loaded.hasValue
        ? null
        : loaded.requireValue
              .where((m) => m.kind == open.$1 && m.channel == open.$2)
              .firstOrNull;

    final List<Widget> content;
    if (opened != null) {
      content = [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () async {
              if (await UnsavedChangesScope.confirmLeave(context) && mounted) {
                setState(() => _open = null);
              }
            },
            icon: const Icon(Icons.chevron_left),
            label: Text(l10n.settingsMessages),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.messageTitle(
            messageKindName(l10n, opened.kind),
            messageChannelName(l10n, opened.channel),
          ),
          style: text.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(messageWhen(l10n, opened, rules), style: muted),
        const SizedBox(height: 18),
        MessageForm(
          key: ValueKey((opened.kind, opened.channel)),
          message: opened,
        ),
      ];
    } else {
      content = [
        Text(l10n.settingsMessages, style: text.headlineMedium),
        const SizedBox(height: 18),
        SettingsCard(
          title: l10n.messagesCard,
          value: loaded,
          onRetry: () => ref.invalidate(centerMessagesProvider),
          builder: (messages) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.messagesHint, style: muted),
              const SizedBox(height: 6),
              for (final kind in MessageKind.values)
                if (messages.any((message) => message.kind == kind)) ...[
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 12),
                  Text(messageKindName(l10n, kind), style: text.titleMedium),
                  for (final message in messages)
                    if (message.kind == kind)
                      _MessageRow(
                        channel: messageChannelName(l10n, message.channel),
                        when: messageWhen(l10n, message, rules),
                        state: message.custom
                            ? l10n.messageOwn
                            : l10n.messageProposed,
                        own: message.custom,
                        action: l10n.documentsOpen,
                        onTap: () => setState(
                          () => _open = (message.kind, message.channel),
                        ),
                      ),
                  const SizedBox(height: 4),
                ],
            ],
          ),
        ),
      ];
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: content,
      ),
    );
  }
}

/// Un canal de un mensaje: por dónde sale, cuándo, y si el texto es el del centro.
class _MessageRow extends StatelessWidget {
  const _MessageRow({
    required this.channel,
    required this.when,
    required this.state,
    required this.own,
    required this.action,
    required this.onTap,
  });

  final String channel;
  final String when;
  final String state;

  /// El texto lo ha escrito el centro.
  final bool own;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              channel,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              when,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ),
          const SizedBox(width: 12),
          // El texto del centro es lo suyo; el propuesto espera a que lo cambie o no.
          StatusTag(
            state,
            tone: own ? StatusTone.highlight : StatusTone.neutral,
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: onTap, child: Text(action)),
        ],
      ),
    );
  }
}
