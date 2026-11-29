import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/visit_flow_providers.dart';
import '../../domain/model/visit_step.dart';
import 'panel_prompt.dart';
import 'visit_step_label.dart';

/// Omitir un paso de la cita: cuál y por qué, con un motivo de la lista del centro o uno
/// escrito. Queda apuntado quién lo omitió.
class SkipStepPrompt extends ConsumerStatefulWidget {
  const SkipStepPrompt({
    required this.steps,
    required this.serviceNames,
    required this.busy,
    required this.onConfirm,
    required this.onBack,
    super.key,
  });

  /// Los pasos que se pueden omitir. Nunca vacía.
  final List<VisitStep> steps;

  /// El nombre de cada servicio de la cita, por su identificador.
  final Map<String, String> serviceNames;

  /// Hay una acción en marcha.
  final bool busy;

  /// Se omite [step], con un motivo de la lista ([reasonId]) o uno escrito ([reasonText]).
  final void Function(VisitStep step, {String? reasonId, String? reasonText})
  onConfirm;
  final VoidCallback onBack;

  @override
  ConsumerState<SkipStepPrompt> createState() => _SkipStepPromptState();
}

class _SkipStepPromptState extends ConsumerState<SkipStepPrompt> {
  final _other = TextEditingController();

  /// El paso elegido. Si solo hay uno, ya viene elegido.
  late String? _stepId = widget.steps.length == 1
      ? widget.steps.single.id
      : null;

  /// El motivo de la lista elegido; `null` si se escribe otro.
  String? _reasonId;

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  void _choose(String? stepId) => setState(() {
    _stepId = stepId;
    _reasonId = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // La cita se pone al día sola: el paso elegido se busca en los que hay ahora.
    final step = widget.steps
        .where((option) => option.id == _stepId)
        .firstOrNull;
    final reasonId = _reasonId;
    final other = _other.text.trim();
    final reasons = step == null
        ? null
        : ref.watch(skipReasonsProvider(step.kind)).value;
    return PanelPrompt(
      title: l10n.skipTitle,
      confirmLabel: l10n.skipConfirm,
      onConfirm:
          widget.busy || step == null || (reasonId == null && other.isEmpty)
          ? null
          : () => widget.onConfirm(
              step,
              reasonId: reasonId,
              reasonText: reasonId == null ? other : null,
            ),
      onBack: widget.busy ? null : widget.onBack,
      children: [
        Text(l10n.skipWarning, style: text.bodyMedium),
        const SizedBox(height: 8),
        // Con muchos motivos, la lista se desplaza sin empujar los botones fuera.
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 250),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final option in widget.steps)
                  if (step == null || option.id == step.id)
                    _Choice(
                      label: visitStepLabel(l10n, option, widget.serviceNames),
                      selected: step != null,
                      // Tocar el paso ya elegido vuelve a enseñarlos todos.
                      onTap: widget.busy || widget.steps.length == 1
                          ? null
                          : () => _choose(step == null ? option.id : null),
                    ),
                if (step != null) ...[
                  const Divider(height: 16, color: AppColors.mist),
                  for (final reason in reasons ?? const [])
                    _Choice(
                      label: reason.description,
                      selected: reason.id == reasonId,
                      onTap: widget.busy
                          ? null
                          : () => setState(() {
                              _reasonId = reason.id;
                              _other.clear();
                            }),
                    ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _other,
                    enabled: !widget.busy,
                    maxLength: 500,
                    // Escribir un motivo propio deja de lado el de la lista.
                    onChanged: (_) => setState(() => _reasonId = null),
                    decoration: InputDecoration(
                      labelText: l10n.skipReasonOther,
                      counterText: '',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Una opción de una lista en la que se elige una sola.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;

  /// `null` si no se puede cambiar.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.accent : AppColors.inkMuted,
                    width: selected ? 7 : 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.ink,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
