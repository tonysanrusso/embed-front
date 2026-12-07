import 'package:embed_shared/ui/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/staff_schedule.dart';
import '../../domain/model/team_member.dart';
import 'roster_week_bar.dart';
import 'settings_card.dart';

/// El cuadrante: qué horario hace cada persona cada día de una semana, todas a la vez.
///
/// Solo se lee: sale de aplicar el horario de cada cual y sus ausencias, que se cambian en
/// su ficha. Salen quienes atienden y quien, sin atender, tenga horario esa semana.
class TeamRoster extends ConsumerStatefulWidget {
  const TeamRoster({required this.members, required this.onOpen, super.key});

  /// El equipo, en el orden en que se lista.
  final List<TeamMember> members;

  /// Se ha tocado a alguien: se abre su ficha, donde se cambia su horario.
  final void Function(TeamMember member) onOpen;

  @override
  ConsumerState<TeamRoster> createState() => _TeamRosterState();
}

class _TeamRosterState extends ConsumerState<TeamRoster> {
  /// La semana que se mira, contada desde esta: 0, la de hoy; 1, la que viene.
  int _week = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final loaded = ref.watch(rosterProvider(_week));
    final roster = loaded.value;
    return SettingsFrame(
      title: l10n.teamRosterCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RosterWeekBar(
            week: _week,
            roster: roster,
            onWeek: (week) => setState(() => _week = week),
          ),
          const SizedBox(height: 8),
          if (roster != null)
            _table(l10n, text, locale, roster)
          else if (loaded.hasError)
            Row(
              children: [
                Expanded(child: Text(l10n.settingsLoadError, style: muted)),
                TextButton(
                  onPressed: () => ref.invalidate(rosterProvider(_week)),
                  child: Text(l10n.retry),
                ),
              ],
            )
          else
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
        ],
      ),
    );
  }

  Widget _table(
    AppLocalizations l10n,
    TextTheme text,
    String locale,
    Roster roster,
  ) {
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final small = text.bodySmall;
    final people = [
      for (final member in widget.members)
        if (member.data.active &&
            (member.data.attends || roster.works(member.id)))
          member,
    ];
    if (people.isEmpty) {
      return Text(l10n.teamRosterNobody, style: muted);
    }
    return Table(
      columnWidths: const {0: FlexColumnWidth(1.6)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(
        horizontalInside: BorderSide(color: AppColors.line),
      ),
      children: [
        TableRow(
          children: [
            const SizedBox.shrink(),
            for (var index = 0; index < Roster.length; index++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Text(
                  DateFormat('EEE d', locale).format(roster.day(index)),
                  // Hoy se distingue: es por donde se empieza a leer.
                  style: roster.day(index) == roster.today
                      ? text.labelLarge
                      : text.labelSmall,
                ),
              ),
          ],
        ),
        for (final member in people)
          TableRow(
            children: [
              InkWell(
                onTap: () => widget.onOpen(member),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(member.data.fullName, style: text.titleMedium),
                ),
              ),
              for (final day in roster.of(member.id))
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  child: Text(
                    switch (day.kind) {
                      // Un tramo por línea, para que quepa en su columna.
                      RosterDayKind.working => [
                        for (final slot in day.slots)
                          '${clockText(slot.opens)}–${clockText(slot.closes)}',
                      ].join('\n'),
                      RosterDayKind.off => '—',
                      RosterDayKind.vacation => l10n.teamExceptionVacation,
                      RosterDayKind.leave => l10n.teamExceptionLeave,
                      RosterDayKind.dayOff => l10n.teamExceptionDayOff,
                    },
                    style: day.kind == RosterDayKind.working
                        ? small
                        : small?.copyWith(color: AppColors.inkMuted),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
