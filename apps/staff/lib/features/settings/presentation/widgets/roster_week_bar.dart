import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/staff_schedule.dart';
import 'schedule_text.dart';

/// La semana que se mira de un cuadrante, y cómo pasar a otra: la anterior, la siguiente,
/// o de vuelta a la de hoy.
class RosterWeekBar extends StatelessWidget {
  const RosterWeekBar({
    required this.week,
    required this.roster,
    required this.onWeek,
    super.key,
  });

  /// La semana que se mira, contada desde esta: 0, la de hoy; 1, la que viene.
  final int week;

  /// Lo leído de esa semana; `null` mientras llega.
  final Roster? roster;

  /// Se ha pedido otra semana.
  final ValueChanged<int> onWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final roster = this.roster;
    return Row(
      children: [
        IconButton(
          tooltip: l10n.teamRosterPrevious,
          onPressed: () => onWeek(week - 1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            roster == null
                ? ''
                : rangeLabel(locale, roster.monday, roster.sunday),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l10n.teamRosterNext,
          onPressed: () => onWeek(week + 1),
          icon: const Icon(Icons.chevron_right),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: week == 0 ? null : () => onWeek(0),
          child: Text(l10n.teamRosterThisWeek),
        ),
      ],
    );
  }
}
