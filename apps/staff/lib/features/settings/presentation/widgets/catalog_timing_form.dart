import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/catalog_editor.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/settings_failure.dart';
import 'catalog_phases_editor.dart';
import 'save_row.dart';
import 'settings_failure_text.dart';

/// Cómo transcurre un servicio: de un tirón o por fases de trabajo y de espera, la
/// limpieza que deja ocupado el espacio después, y los días que conviene dejar entre una
/// sesión y la siguiente.
class CatalogTimingForm extends ConsumerStatefulWidget {
  const CatalogTimingForm({
    required this.sheet,
    required this.onChanged,
    super.key,
  });

  final ServiceSheet sheet;

  /// Han cambiado los tiempos del servicio.
  final VoidCallback onChanged;

  @override
  ConsumerState<CatalogTimingForm> createState() => _CatalogTimingFormState();
}

class _CatalogTimingFormState extends ConsumerState<CatalogTimingForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late ServiceTiming _saved = widget.sheet.timing;
  late List<ServicePhase> _phases = _saved.phases;
  late final _cleanup = TextEditingController(
    text: _saved.cleanupMinutes?.toString() ?? '0',
  );
  late final _days = TextEditingController(
    text: _saved.minDaysBetween?.toString() ?? '',
  );
  late bool _cleanupBusy = _saved.cleanupBusy;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _cleanup.dispose();
    _days.dispose();
    super.dispose();
  }

  /// Lo escrito, tal como se guardaría. Un campo vacío de limpieza es que no hay.
  ServiceTiming get _typed {
    final cleanup = _cleanup.text.trim();
    final days = _days.text.trim();
    final minutes = cleanup.isEmpty ? 0 : int.tryParse(cleanup);
    return ServiceTiming(
      phases: _phases,
      cleanupMinutes: minutes,
      // Sin limpieza no hay a quién ocupar.
      cleanupBusy: (minutes ?? 0) > 0 && _cleanupBusy,
      minDaysBetween: days.isEmpty ? null : int.tryParse(days) ?? -1,
    );
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save(ServiceTiming timing) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final saved = await ref
          .read(catalogEditorProvider)
          .saveTiming(widget.sheet.id, timing);
      _saved = saved.timing;
      _justSaved = true;
      widget.onChanged();
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final typed = _typed;
    final failure = _failure;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.catalogTimingFlow, style: text.titleMedium),
        const SizedBox(height: 10),
        CatalogPhasesEditor(
          initial: _saved.phases,
          plainLabel: l10n.catalogTimingStraight,
          phasedLabel: l10n.catalogTimingPhased,
          enabled: !_busy,
          onChanged: (phases) => _touch(() => _phases = phases),
        ),
        const Divider(height: 28, color: AppColors.line),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 300,
              child: FieldNudge(
                child: TextField(
                  controller: _cleanup,
                  onChanged: (_) => _touch(() {}),
                  keyboardType: TextInputType.number,
                  inputFormatters: digits,
                  maxLength: 3,
                  decoration: InputDecoration(
                    labelText: l10n.catalogCleanup,
                    helperText: l10n.catalogCleanupHint,
                    counterText: '',
                    errorText: typed.cleanupValid
                        ? null
                        : l10n.catalogCleanupInvalid,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Solo tiene sentido si hay algo que limpiar.
            if ((typed.cleanupMinutes ?? 0) > 0)
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.catalogCleanupBusy,
                              style: text.bodyLarge?.copyWith(
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              l10n.catalogCleanupBusyHint,
                              style: text.bodySmall?.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Switch(
                      value: _cleanupBusy,
                      onChanged: (value) => _touch(() => _cleanupBusy = value),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: 300,
            child: FieldNudge(
              child: TextField(
                controller: _days,
                onChanged: (_) => _touch(() {}),
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                maxLength: 4,
                decoration: InputDecoration(
                  labelText: l10n.catalogMinDays,
                  helperText: l10n.catalogMinDaysHint,
                  counterText: '',
                  errorText: typed.minDaysValid
                      ? null
                      : l10n.catalogMinDaysInvalid,
                ),
              ),
            ),
          ),
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 14),
        SaveRow(
          saved: _justSaved,
          changed: typed != _saved,
          onSave: _busy || !typed.valid || typed == _saved
              ? null
              : () => _save(typed),
        ),
      ],
    );
  }
}
