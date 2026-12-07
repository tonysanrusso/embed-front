import 'package:embed_shared/ui/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/staff_schedule.dart';
import 'roster_week_bar.dart';
import 'schedule_text.dart';
import 'settings_card.dart';

/// El horario de quien tiene la sesión, semana a semana: qué días trabaja y a qué horas, y
/// cuándo libra o está de vacaciones.
///
/// Solo se lee: es su fila del cuadrante, que lleva quien administra el centro. Lo ve
/// cualquiera del equipo, atienda o no.
class OwnSchedule extends ConsumerStatefulWidget {
  const OwnSchedule({required this.employeeId, super.key});

  /// Quien tiene la sesión.
  final String employeeId;

  @override
  ConsumerState<OwnSchedule> createState() => _OwnScheduleState();
}

class _OwnScheduleState extends ConsumerState<OwnSchedule> {
  /// La semana que se mira, contada desde esta: 0, la de hoy; 1, la que viene.
  int _week = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final loaded = ref.watch(rosterProvider(_week));
    final roster = loaded.value;
    return SettingsFrame(
      title: l10n.ownScheduleCard,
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
            _days(l10n, text, roster)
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
          const SizedBox(height: 14),
          Text(l10n.ownScheduleAbout, style: text.bodySmall),
        ],
      ),
    );
  }

  Widget _days(AppLocalizations l10n, TextTheme text, Roster roster) {
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyLarge?.copyWith(color: AppColors.inkMuted);
    final days = roster.of(widget.employeeId);
    // Sin horario puesto no hay siete descansos que enseñar.
    if (days.every((day) => day.kind == RosterDayKind.off)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(l10n.ownScheduleNone, style: muted),
      );
    }
    return Column(
      children: [
        for (var index = 0; index < Roster.length; index++) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 170,
                  child: Text(
                    _dayName(l10n, locale, roster, index),
                    // Hoy se distingue: es por donde se empieza a leer.
                    style: roster.day(index) == roster.today
                        ? text.titleMedium
                        : text.bodyLarge,
                  ),
                ),
                Expanded(
                  child: Text(
                    switch (days[index].kind) {
                      RosterDayKind.working => hoursLabel(days[index].slots),
                      RosterDayKind.off => l10n.ownScheduleRest,
                      RosterDayKind.vacation => l10n.teamExceptionVacation,
                      RosterDayKind.leave => l10n.teamExceptionLeave,
                      RosterDayKind.dayOff => l10n.teamExceptionDayOff,
                    },
                    style: days[index].kind == RosterDayKind.working
                        ? text.bodyLarge
                        : muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// «Lunes 16» y, el de hoy, «Hoy, viernes 20».
  static String _dayName(
    AppLocalizations l10n,
    String locale,
    Roster roster,
    int index,
  ) {
    final name = DateFormat('EEEE d', locale).format(roster.day(index));
    return roster.day(index) == roster.today
        ? l10n.ownScheduleToday(name)
        : toBeginningOfSentenceCase(name);
  }
}
