import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/add_button.dart';
import 'package:embed_shared/ui/widgets/inline_error.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/catalog.dart';

/// Una fase mientras se edita: lo que es y el campo de lo que dura.
class _PhaseDraft {
  _PhaseDraft(this.kind, int? minutes)
    : minutes = TextEditingController(text: minutes?.toString() ?? '');

  PhaseKind kind;
  final TextEditingController minutes;
}

/// Las fases de trabajo y de espera de un servicio o de una de sus variantes: se elige si
/// las lleva y, si las lleva, cuáles. No guarda nada: dice lo escrito a quien lo usa.
class CatalogPhasesEditor extends StatefulWidget {
  const CatalogPhasesEditor({
    required this.initial,
    required this.plainLabel,
    required this.phasedLabel,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  /// Las que hay al empezar; vacía si no lleva.
  final List<ServicePhase> initial;

  /// Cómo se llama no llevar fases, y llevarlas.
  final String plainLabel;
  final String phasedLabel;

  /// Lo escrito ha cambiado: las fases tal como están, valgan o no.
  final ValueChanged<List<ServicePhase>> onChanged;

  /// Mientras se guarda no se quita ni se añade.
  final bool enabled;

  @override
  State<CatalogPhasesEditor> createState() => _CatalogPhasesEditorState();
}

class _CatalogPhasesEditorState extends State<CatalogPhasesEditor> {
  late final _phases = [
    for (final phase in widget.initial) _PhaseDraft(phase.kind, phase.minutes),
  ];

  @override
  void dispose() {
    for (final phase in _phases) {
      phase.minutes.dispose();
    }
    super.dispose();
  }

  List<ServicePhase> get _typed => [
    for (final phase in _phases)
      ServicePhase(
        kind: phase.kind,
        minutes: int.tryParse(phase.minutes.text.trim()),
      ),
  ];

  void _touch(VoidCallback change) {
    setState(change);
    widget.onChanged(_typed);
  }

  /// Lo más corriente: trabajar, esperar a que actúe y volver a trabajar.
  void _start() => _touch(() {
    _phases.addAll([
      _PhaseDraft(PhaseKind.work, 30),
      _PhaseDraft(PhaseKind.wait, 20),
      _PhaseDraft(PhaseKind.work, 20),
    ]);
  });

  void _clear() => _touch(() {
    for (final phase in _phases) {
      phase.minutes.dispose();
    }
    _phases.clear();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final typed = _typed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OptionButton(
              label: widget.plainLabel,
              selected: _phases.isEmpty,
              pill: true,
              onTap: _phases.isEmpty ? null : _clear,
            ),
            OptionButton(
              label: widget.phasedLabel,
              selected: _phases.isNotEmpty,
              pill: true,
              onTap: _phases.isNotEmpty ? null : _start,
            ),
          ],
        ),
        if (_phases.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l10n.catalogTimingPhasedHint, style: muted),
          const SizedBox(height: 6),
          for (final (index, phase) in _phases.indexed) ...[
            const Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text('${index + 1}.', style: muted),
                  ),
                  OptionButton(
                    label: l10n.catalogPhaseWork,
                    selected: phase.kind == PhaseKind.work,
                    pill: true,
                    onTap: () => _touch(() => phase.kind = PhaseKind.work),
                  ),
                  const SizedBox(width: 8),
                  OptionButton(
                    label: l10n.catalogPhaseWait,
                    selected: phase.kind == PhaseKind.wait,
                    pill: true,
                    onTap: () => _touch(() => phase.kind = PhaseKind.wait),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 160,
                    child: TextField(
                      controller: phase.minutes,
                      onChanged: (_) => _touch(() {}),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 4,
                      decoration: InputDecoration(
                        labelText: l10n.catalogPhaseMinutes,
                        counterText: '',
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.enabled
                        ? () => _touch(
                            () => _phases.removeAt(index).minutes.dispose(),
                          )
                        : null,
                    child: Text(l10n.teamShiftRemove),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 1, color: AppColors.line),
          Row(
            children: [
              AddButton(
                label: l10n.catalogPhaseAdd,
                onPressed:
                    widget.enabled && _phases.length < ServicePhase.maxInARow
                    ? () => _touch(
                        () => _phases.add(_PhaseDraft(PhaseKind.work, 20)),
                      )
                    : null,
              ),
              const Spacer(),
              Text(
                l10n.catalogPhasesTotal(ServicePhase.totalOf(typed)),
                style: muted,
              ),
            ],
          ),
          if (!ServicePhase.rowValid(typed))
            InlineError(l10n.catalogPhasesInvalid, small: true),
        ],
      ],
    );
  }
}
