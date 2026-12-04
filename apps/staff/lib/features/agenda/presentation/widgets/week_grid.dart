import 'dart:math' as math;

import 'package:embed_shared/ui/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/agenda_day.dart';
import '../../domain/model/agenda_week.dart';
import '../../domain/model/minute_span.dart';
import 'grid_parts.dart';

/// La vista de la semana: la agenda de una profesional de lunes a domingo, con una columna
/// por día y el tiempo hacia abajo. Sus citas son las mismas tarjetas que en el día.
class WeekGrid extends StatelessWidget {
  const WeekGrid({
    required this.week,
    required this.professionalId,
    required this.today,
    required this.nowMinute,
    required this.onOpen,
    required this.onOpenDay,
    required this.onTapFree,
    super.key,
  });

  /// Algo más apretada que la del día: aquí se mira la semana entera, no una mañana.
  static const _hourHeight = 84.0;
  static const _pixelsPerMinute = _hourHeight / 60;
  static const _gutterWidth = 56.0;
  static const _headerHeight = 76.0;

  /// Por debajo de esto una cita ya no se lee: la rejilla se desliza de lado.
  static const _minColumnWidth = 132.0;

  final AgendaWeek week;

  /// De quién es la semana que se ve.
  final String professionalId;

  /// El día de hoy en la sede, para señalarlo; `null` mientras no se sabe.
  final DateTime? today;

  /// La hora actual en la sede.
  final int? nowMinute;

  /// Se ha tocado un servicio de ese día: abre el detalle de su cita.
  final void Function(DateTime day, String appointmentId) onOpen;

  /// Se ha tocado la cabecera de un día: se pasa a verlo entero.
  final ValueChanged<DateTime> onOpenDay;

  /// Se ha tocado un rato sin nada de ese día, a esa hora; `null` si quien mira no
  /// reserva ni bloquea.
  final void Function(DateTime day, int minute)? onTapFree;

  @override
  Widget build(BuildContext context) {
    final span = week.visibleSpan;
    final now = nowMinute;
    final onTapFree = this.onTapFree;
    final todayIndex = switch (today) {
      final today? when week.contains(today) => today.weekday - DateTime.monday,
      _ => null,
    };
    final showNow =
        todayIndex != null &&
        now != null &&
        now >= span.start &&
        now <= span.end;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnWidth = math.max(
          _minColumnWidth,
          (constraints.maxWidth - _gutterWidth) / AgendaWeek.length,
        );
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: _gutterWidth + columnWidth * AgendaWeek.length,
            height: constraints.maxHeight,
            child: Column(
              children: [
                Container(
                  height: _headerHeight,
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.mist)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: _gutterWidth),
                      for (var index = 0; index < AgendaWeek.length; index++)
                        SizedBox(
                          key: ValueKey('day-$index'),
                          width: columnWidth,
                          child: _DayHeader(
                            date: week.dayAt(index),
                            day: week.days[index],
                            services: week
                                .columnOf(index, professionalId)
                                ?.entries
                                .length,
                            today: index == todayIndex,
                            onOpen: () => onOpenDay(week.dayAt(index)),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      height: span.length * _pixelsPerMinute + 12,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: _gutterWidth,
                            child: HourGutter(
                              span: span,
                              nowMinute: showNow ? now : null,
                              pixelsPerMinute: _pixelsPerMinute,
                            ),
                          ),
                          for (
                            var index = 0;
                            index < AgendaWeek.length;
                            index++
                          )
                            SizedBox(
                              key: ValueKey('column-$index'),
                              width: columnWidth,
                              child: _column(index, span, showNow, onTapFree),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// La columna de un día: la de esa profesional o, si ese día no tiene turno ni nada
  /// apuntado, una sombreada entera.
  Widget _column(
    int index,
    MinuteSpan span,
    bool showNow,
    void Function(DateTime day, int minute)? onTapFree,
  ) {
    final column = week.columnOf(index, professionalId);
    final date = week.dayAt(index);
    final isToday = today != null && date == today;
    return ScheduleColumn(
      shifts: column?.shifts ?? const [],
      entries: column?.entries ?? const [],
      blocks: column?.blocks ?? const [],
      span: span,
      nowMinute: showNow && isToday ? nowMinute : null,
      pixelsPerMinute: _pixelsPerMinute,
      onOpen: (appointmentId) => onOpen(date, appointmentId),
      // Donde no trabaja no hay rato que dar.
      onTapFree: onTapFree == null || column == null
          ? null
          : (minute) => onTapFree(date, minute),
      // Los bloqueos se llevan desde la vista del día.
      onTapBlock: null,
    );
  }
}

/// La cabecera de un día de la semana: cuál es, y qué tiene.
class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.date,
    required this.day,
    required this.services,
    required this.today,
    required this.onOpen,
  });

  final DateTime date;
  final AgendaDay day;

  /// Cuántos servicios tiene ese día la profesional; `null` si no tiene turno ni nada.
  final int? services;
  final bool today;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final services = this.services;
    // Lo que el día tiene, en una línea: que el centro cierra manda sobre lo demás.
    final about = !day.opening.open && (services ?? 0) == 0
        ? l10n.agendaWeekClosed
        : services == null
        ? l10n.agendaWeekOff
        : l10n.agendaServices(services);
    return Semantics(
      button: true,
      label: l10n.agendaWeekOpenDay(DateFormat.MMMMEEEEd(locale).format(date)),
      child: InkWell(
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.mist)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    DateFormat.E(locale).format(date).toUpperCase(),
                    style: text.labelSmall?.copyWith(
                      color: today ? AppColors.accent : AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Hoy, con su número sobre el acento.
                  Container(
                    constraints: const BoxConstraints(minWidth: 30),
                    height: 30,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: today ? AppColors.accent : null,
                      borderRadius: const BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Text(
                      '${date.day}',
                      style: text.headlineMedium?.copyWith(
                        fontSize: 19,
                        color: today ? AppColors.white : AppColors.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                about,
                style: text.bodySmall?.copyWith(fontSize: 12, height: 1.3),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
