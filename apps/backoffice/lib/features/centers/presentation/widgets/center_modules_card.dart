import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/panel_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/center_editor.dart';
import '../../domain/model/center_detail.dart';
import '../../domain/model/centers_failure.dart';
import 'centers_failure_text.dart';

/// Los módulos del centro. Los enciende y apaga superadmin; apagar uno le quita al centro
/// algo que estaba usando, así que se confirma.
class CenterModulesCard extends ConsumerStatefulWidget {
  const CenterModulesCard({
    required this.center,
    required this.superadmin,
    super.key,
  });

  final CenterDetail center;
  final bool superadmin;

  @override
  ConsumerState<CenterModulesCard> createState() => _CenterModulesCardState();
}

class _CenterModulesCardState extends ConsumerState<CenterModulesCard> {
  /// El módulo que se va a apagar, mientras se confirma.
  CenterModule? _askingOff;
  bool _busy = false;
  String? _error;

  Future<void> _set(CenterModule module, {required bool enabled}) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(centerEditorProvider)
          .setModule(widget.center.id, module, enabled: enabled);
      if (mounted) {
        setState(() {
          _busy = false;
          _askingOff = null;
        });
      }
    } on CentersFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = centersFailureText(
            l10n,
            failure,
            fallback: l10n.centerModuleError,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final center = widget.center;
    final askingOff = _askingOff;
    final error = _error;

    String name(CenterModule module) => switch (module) {
      CenterModule.clinicalRecord => l10n.moduleClinicalRecord,
      CenterModule.clinicalPhotos => l10n.moduleClinicalPhotos,
    };

    String about(CenterModule module) => switch (module) {
      CenterModule.clinicalRecord => l10n.moduleClinicalRecordAbout,
      CenterModule.clinicalPhotos => l10n.moduleClinicalPhotosAbout,
    };

    // Las fotos se guardan en la ficha: encendidas sin ella, no están en vigor. No se
    // apagan: vuelven solas cuando la ficha se enciende.
    final record = center.modules.contains(CenterModule.clinicalRecord);
    final photos = center.modules.contains(CenterModule.clinicalPhotos);

    return PanelCard(
      title: l10n.centerModulesTitle,
      children: [
        if (askingOff != null) ...[
          Text(
            l10n.centerModuleOffAsk(name(askingOff)),
            style: text.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(l10n.centerModuleOffAbout, style: muted),
          if (askingOff == CenterModule.clinicalRecord && photos) ...[
            const SizedBox(height: 6),
            Text(l10n.centerModuleOffPhotosToo, style: muted),
          ],
          if (error != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: error),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _askingOff = null;
                        _error = null;
                      }),
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _busy ? null : () => _set(askingOff, enabled: false),
                child: Text(l10n.centerModuleOff),
              ),
            ],
          ),
        ] else ...[
          for (final module in CenterModule.values)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.mist)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name(module),
                            style: text.bodyLarge?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                          Text(about(module), style: muted),
                          if (module == CenterModule.clinicalPhotos &&
                              photos &&
                              !record)
                            Text(
                              l10n.modulePhotosNeedRecord,
                              style: text.bodyMedium?.copyWith(
                                color: AppColors.warning,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      key: ValueKey(module),
                      value: center.modules.contains(module),
                      onChanged: !widget.superadmin || _busy
                          ? null
                          : (on) => on
                                ? _set(module, enabled: true)
                                : setState(() {
                                    _askingOff = module;
                                    _error = null;
                                  }),
                    ),
                  ],
                ),
              ),
            ),
          if (error != null) ...[
            const SizedBox(height: 8),
            NoticeBanner(text: error),
          ],
          if (!widget.superadmin) ...[
            const SizedBox(height: 8),
            Text(l10n.centerModulesSuperadminOnly, style: muted),
          ],
        ],
      ],
    );
  }
}
