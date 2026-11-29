import 'package:embed_shared/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/client_words.dart';
import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/agenda_appointment.dart';

/// Lo que recepción tiene entre manos ahora mismo, encima de la agenda de hoy: quién ha
/// llegado y espera, y quién ha terminado y aún no ha pagado. Cada nombre abre su cita.
class NowStrip extends StatelessWidget {
  const NowStrip({
    required this.waiting,
    required this.toCharge,
    required this.onOpen,
    super.key,
  });

  final List<AgendaAppointment> waiting;
  final List<AgendaAppointment> toCharge;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final walkIn = l10n.agendaWalkIn(ClientWords.of(context).singularTitle);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.stone,
        border: Border(bottom: BorderSide(color: AppColors.mist)),
      ),
      // Si son muchas, la franja se desliza: no crece ni tapa la agenda.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Row(
          children: [
            if (waiting.isNotEmpty) ...[
              Text(l10n.nowWaiting, style: text.labelSmall),
              for (final appointment in waiting)
                _NowChip(
                  label:
                      '${appointment.clientName ?? walkIn} · '
                      '${clockText(appointment.span.start)}',
                  onTap: () => onOpen(appointment.id),
                ),
            ],
            if (waiting.isNotEmpty && toCharge.isNotEmpty)
              const SizedBox(width: 28),
            if (toCharge.isNotEmpty) ...[
              Text(l10n.nowToCharge, style: text.labelSmall),
              for (final appointment in toCharge)
                _NowChip(
                  label:
                      '${appointment.clientName ?? walkIn} · '
                      '${moneyText(appointment.total, appointment.currency)}',
                  onTap: () => onOpen(appointment.id),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NowChip extends StatelessWidget {
  const _NowChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          backgroundColor: AppColors.white,
        ),
        child: Text(label),
      ),
    );
  }
}
