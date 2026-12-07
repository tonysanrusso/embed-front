import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/files/image_picker.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/business_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// El logo del centro, que sale arriba en el ticket: se ve el que hay, se elige otro de
/// las imágenes de la tablet o se quita.
class BusinessLogoCard extends ConsumerStatefulWidget {
  const BusinessLogoCard({super.key});

  /// Con ese lado mayor sobra para un ticket, y pesa poco.
  static const _maxSide = 512;

  @override
  ConsumerState<BusinessLogoCard> createState() => _BusinessLogoCardState();
}

class _BusinessLogoCardState extends ConsumerState<BusinessLogoCard> {
  /// Se ha pedido quitarlo y falta confirmarlo.
  bool _confirmingRemove = false;
  bool _busy = false;

  /// Lo elegido no se ha podido leer como imagen.
  bool _unreadable = false;
  SettingsFailure? _failure;

  Future<void> _run(Future<void> Function(BusinessEditor editor) change) async {
    setState(() {
      _busy = true;
      _failure = null;
      _unreadable = false;
      _confirmingRemove = false;
    });
    try {
      await change(ref.read(businessEditorProvider));
      // Hasta que no se ve cómo ha quedado no se deja seguir.
      await ref.read(centerLogoProvider.future);
    } on SettingsFailure catch (failure) {
      _failure = failure;
    } on ImageNotRead {
      _unreadable = true;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _choose() => _run((editor) async {
    final image = await ref.read(imagePickerProvider)(
      maxSide: BusinessLogoCard._maxSide,
    );
    // Sin imagen, se ha cerrado sin elegir: no cambia nada.
    if (image != null) {
      await editor.saveLogo(image);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final failure = _failure;

    return SettingsCard(
      title: l10n.logoCard,
      value: ref.watch(centerLogoProvider),
      onRetry: () => ref.invalidate(centerLogoProvider),
      builder: (logo) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 176,
                height: 88,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.stone,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: logo == null
                    ? Text(l10n.logoNone, style: muted)
                    : Image.memory(
                        logo,
                        fit: BoxFit.contain,
                        semanticLabel: l10n.logoCard,
                      ),
              ),
              const SizedBox(width: 18),
              Expanded(child: Text(l10n.logoHint, style: muted)),
            ],
          ),
          if (_unreadable) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: l10n.logoUnreadable),
          ],
          if (failure != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: settingsFailureText(l10n, failure)),
          ],
          const SizedBox(height: 14),
          if (_confirmingRemove)
            Row(
              children: [
                Expanded(
                  child: Text(l10n.logoRemoveConfirm, style: text.bodyMedium),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () => setState(() => _confirmingRemove = false),
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _run((editor) => editor.removeLogo()),
                  child: Text(l10n.logoRemove),
                ),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (logo != null) ...[
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _confirmingRemove = true),
                    child: Text(l10n.logoRemove),
                  ),
                  const SizedBox(width: 8),
                ],
                OutlinedButton(
                  onPressed: _busy ? null : _choose,
                  child: Text(logo == null ? l10n.logoChoose : l10n.logoChange),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
