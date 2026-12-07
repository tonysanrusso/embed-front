import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/client_words.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/visit_step.dart';
import 'visit_step_label.dart';

/// Lo que hay que resolver antes de que la clienta pase a cabina: cada paso, si ya está
/// hecho y, si no, a quién le toca.
class VisitStepsList extends StatelessWidget {
  const VisitStepsList({
    required this.steps,
    required this.serviceNames,
    required this.visitOver,
    super.key,
  });

  final List<VisitStep> steps;

  /// La visita ya ha terminado: lo que falta ya no le toca a nadie, quedó sin hacer.
  final bool visitOver;

  /// El nombre de cada servicio de la cita, por su identificador.
  final Map<String, String> serviceNames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          visitOver ? l10n.flowOfTheVisit : l10n.flowBeforeStart,
          style: text.labelSmall,
        ),
        const SizedBox(height: 4),
        for (final step in steps)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                _Mark(status: step.status),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    visitStepLabel(l10n, step, serviceNames),
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: step.pending && !visitOver
                          ? AppColors.ink
                          : AppColors.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Lo resuelto lleva su etiqueta; lo que falta dice a quién le toca, que no
                // es un estado sino de quién depende.
                switch (step.status) {
                  VisitStepStatus.done => StatusTag(
                    l10n.stepDone,
                    tone: StatusTone.positive,
                  ),
                  VisitStepStatus.skipped => StatusTag(
                    l10n.stepSkipped,
                    tone: StatusTone.inactive,
                  ),
                  // Con la visita terminada ya no depende de nadie: no se hizo.
                  VisitStepStatus.pending when visitOver => StatusTag(
                    l10n.stepLeftUndone,
                    tone: StatusTone.inactive,
                  ),
                  VisitStepStatus.pending => Text(
                    step.forClient
                        ? ClientWords.sentence(ClientWords.of(context).the)
                        : l10n.stepByFrontDesk,
                    style: text.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkSoft,
                    ),
                  ),
                },
              ],
            ),
          ),
      ],
    );
  }
}

/// El círculo de un paso: lleno si está hecho, tachado si se omitió y vacío si falta.
class _Mark extends StatelessWidget {
  const _Mark({required this.status});

  final VisitStepStatus status;

  @override
  Widget build(BuildContext context) {
    final done = status == VisitStepStatus.done;
    return ExcludeSemantics(
      child: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? AppColors.accent : null,
          border: Border.all(
            color: done ? AppColors.accent : AppColors.inkMuted,
            width: 1.5,
          ),
        ),
        child: switch (status) {
          VisitStepStatus.done => const Icon(
            Icons.check,
            size: 14,
            color: AppColors.white,
          ),
          VisitStepStatus.skipped => const Icon(
            Icons.remove,
            size: 14,
            color: AppColors.inkMuted,
          ),
          VisitStepStatus.pending => null,
        },
      ),
    );
  }
}
