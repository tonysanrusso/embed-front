import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/widgets/panel_card.dart';
import '../../../l10n/app_localizations.dart';
import '../application/platform_ports.dart';
import '../domain/model/app_version.dart';
import '../domain/model/platform_failure.dart';

/// La versión mínima de la app que la plataforma admite, en la tablet y en la web. La ve
/// todo el equipo del panel; subirla deja sin trabajar a las apps que queden por debajo
/// hasta que se actualicen, y solo lo hace un superadmin.
class AppVersionsScreen extends ConsumerWidget {
  const AppVersionsScreen({required this.superadmin, super.key});

  final bool superadmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final versions = ref.watch(appVersionsProvider);
    final loaded = versions.value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      children: [
        Text(l10n.sectionAppVersion, style: text.headlineMedium),
        const SizedBox(height: 6),
        Text(
          l10n.appVersionAbout,
          style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
        ),
        const SizedBox(height: 24),
        // Con un fallo manda el fallo: una versión de antes de cambiarla no es la que hay.
        if (loaded == null || versions.hasError)
          versions.hasError
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.appVersionLoadError, style: text.bodyLarge),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => ref.invalidate(appVersionsProvider),
                      child: Text(l10n.retry),
                    ),
                  ],
                )
              : const Align(
                  alignment: Alignment.centerLeft,
                  child: CircularProgressIndicator(),
                )
        else
          for (final version in loaded)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _VersionCard(
                // Con otra mínima es otra tarjeta: empieza con lo que hay.
                key: ValueKey((version.kind, version.minimum)),
                version: version,
                superadmin: superadmin,
              ),
            ),
      ],
    );
  }
}

class _VersionCard extends ConsumerStatefulWidget {
  const _VersionCard({
    required this.version,
    required this.superadmin,
    super.key,
  });

  final AppVersion version;
  final bool superadmin;

  @override
  ConsumerState<_VersionCard> createState() => _VersionCardState();
}

class _VersionCardState extends ConsumerState<_VersionCard> {
  late final _minimum = TextEditingController(text: widget.version.minimum);

  /// Se ha pedido cambiarla: falta decir que sí, sabiendo lo que pasa.
  bool _confirming = false;
  bool _busy = false;
  PlatformFailure? _failure;

  @override
  void dispose() {
    _minimum.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(appVersionsEditorProvider)
          .setMinimum(widget.version.kind, _minimum.text);
    } on PlatformFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _confirming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final typed = _minimum.text.trim();
    final valid = AppVersion.valid(typed);
    final changed = typed != widget.version.minimum;
    final failure = _failure;
    return PanelCard(
      title: switch (widget.version.kind) {
        AppKind.tablet => l10n.appVersionTablet,
        AppKind.web => l10n.appVersionWeb,
      },
      children: [
        Text(
          l10n.appVersionCurrent(widget.version.minimum),
          style: text.titleMedium,
        ),
        if (!widget.superadmin) ...[
          const SizedBox(height: 6),
          Text(
            l10n.appVersionSupport,
            style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
        ] else ...[
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 220,
                child: FieldNudge(
                  child: TextField(
                    controller: _minimum,
                    enabled: !_busy && !_confirming,
                    onChanged: (_) => setState(() => _failure = null),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.appVersionMinimum,
                      errorText: changed && !valid
                          ? l10n.appVersionInvalid
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (!_confirming)
                FilledButton(
                  onPressed: changed && valid && !_busy
                      ? () => setState(() => _confirming = true)
                      : null,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: Text(l10n.appVersionChange),
                ),
            ],
          ),
          if (_confirming) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: l10n.appVersionConfirm(typed), blocking: false),
            const SizedBox(height: 12),
            Row(
              children: [
                FilledButton(
                  onPressed: _busy ? null : _save,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: Text(l10n.appVersionConfirmYes(typed)),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() => _confirming = false),
                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ],
          if (failure != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(
              text: switch (failure.reason) {
                PlatformFailureReason.unreachable => l10n.errorUnreachable,
                PlatformFailureReason.invalid => l10n.appVersionInvalid,
                PlatformFailureReason.forbidden => l10n.appVersionSupport,
                PlatformFailureReason.unexpected => l10n.appVersionSaveError,
              },
            ),
          ],
        ],
      ],
    );
  }
}
