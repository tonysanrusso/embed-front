import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/widgets/initials_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/agenda_block.dart';
import '../../domain/model/agenda_column.dart';
import '../../domain/model/agenda_day.dart';
import 'grid_parts.dart';

/// La vista del día: una columna por profesional y el tiempo hacia abajo.
class DayGrid extends StatelessWidget {
  const DayGrid({
    required this.schedule,
    required this.nowMinute,
    required this.onOpen,
    required this.onTapFree,
    required this.onTapBlock,
    super.key,
  });

  static const _hourHeight = 110.0;
  static const _pixelsPerMinute = _hourHeight / 60;
  static const _gutterWidth = 56.0;
  static const _headerHeight = 64.0;
  static const _minColumnWidth = 168.0;

  final AgendaDay schedule;

  /// La hora actual si se está viendo el día de hoy; `null` en cualquier otro día.
  final int? nowMinute;

  /// Se ha tocado un servicio: abre el detalle de su cita, por su identificador.
  final ValueChanged<String> onOpen;

  /// Se ha tocado un rato sin nada en la columna de una profesional, a esa hora; `null`
  /// si quien mira no bloquea agendas.
  final void Function(AgendaColumn column, int minute)? onTapFree;

  /// Se ha tocado un bloqueo de una profesional; `null` si quien mira no los lleva.
  final void Function(AgendaColumn column, AgendaBlock block)? onTapBlock;

  @override
  Widget build(BuildContext context) {
    final span = schedule.visibleSpan;
    final columns = schedule.columns;
    final now = nowMinute;
    final showNow = now != null && now >= span.start && now <= span.end;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnWidth = math.max(
          _minColumnWidth,
          (constraints.maxWidth - _gutterWidth) / columns.length,
        );
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: _gutterWidth + columnWidth * columns.length,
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
                      for (final column in columns)
                        SizedBox(
                          key: ValueKey(column.professional.id),
                          width: columnWidth,
                          child: _ColumnHeader(column: column),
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
                          for (final column in columns)
                            SizedBox(
                              key: ValueKey(column.professional.id),
                              width: columnWidth,
                              child: ScheduleColumn(
                                shifts: column.shifts,
                                entries: column.entries,
                                blocks: column.blocks,
                                span: span,
                                nowMinute: showNow ? now : null,
                                pixelsPerMinute: _pixelsPerMinute,
                                onOpen: onOpen,
                                onTapFree: switch (onTapFree) {
                                  null => null,
                                  final tap => (minute) => tap(column, minute),
                                },
                                onTapBlock: switch (onTapBlock) {
                                  null => null,
                                  final tap => (block) => tap(column, block),
                                },
                              ),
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
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({required this.column});

  final AgendaColumn column;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final color = column.professional.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.mist)),
      ),
      child: Row(
        children: [
          InitialsAvatar(
            name: column.professional.fullName,
            size: 36,
            color: color == null ? null : Color(color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  column.professional.fullName,
                  style: text.titleMedium?.copyWith(fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l10n.agendaServices(column.entries.length),
                  style: text.bodySmall?.copyWith(fontSize: 12, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
