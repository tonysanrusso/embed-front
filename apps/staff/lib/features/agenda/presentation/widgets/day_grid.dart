import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/widgets/initials_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/agenda_block.dart';
import '../../domain/model/agenda_column.dart';
import '../../domain/model/agenda_day.dart';
import '../../domain/model/agenda_entry.dart';
import '../../domain/model/minute_span.dart';
import 'grid_parts.dart';

/// La vista del día: una columna por profesional, o por espacio, y el tiempo hacia abajo.
class DayGrid extends StatelessWidget {
  const DayGrid({
    required this.schedule,
    required this.byRoom,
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

  /// Las columnas son los espacios del centro y no las profesionales: se ve qué cabina
  /// está ocupada y cuál libre. Ahí solo se mira y se abre una cita; reservar y bloquear
  /// se hacen en la columna de una profesional.
  final bool byRoom;

  /// La hora actual si se está viendo el día de hoy; `null` en cualquier otro día.
  final int? nowMinute;

  /// Se ha tocado un servicio: abre el detalle de su cita, por su identificador.
  final ValueChanged<String> onOpen;

  /// Se ha tocado un rato sin nada en la columna de una profesional, a esa hora; `null`
  /// si quien mira no puede ni reservar ni bloquear agendas.
  final void Function(AgendaColumn column, int minute)? onTapFree;

  /// Se ha tocado un bloqueo de una profesional; `null` si quien mira no los lleva.
  final void Function(AgendaColumn column, AgendaBlock block)? onTapBlock;

  @override
  Widget build(BuildContext context) {
    final span = schedule.visibleSpan;
    final now = nowMinute;
    final columns = [
      if (byRoom)
        for (final room in schedule.rooms)
          _Lane(
            id: room.id,
            header: _LaneHeader(
              name: room.name,
              count: room.entries.length,
              leading: _RoomDot(color: room.color),
            ),
            // Un espacio no tiene turnos: está todo el día.
            shifts: [span],
            entries: room.entries,
            blocks: room.blocks,
          )
      else
        for (final column in schedule.columns)
          _Lane(
            id: column.professional.id,
            header: _LaneHeader(
              name: column.professional.fullName,
              count: column.entries.length,
              leading: InitialsAvatar(
                name: column.professional.fullName,
                size: 36,
                color: switch (column.professional.color) {
                  null => null,
                  final color => Color(color),
                },
              ),
            ),
            shifts: column.shifts,
            entries: column.entries,
            blocks: column.blocks,
            onTapFree: switch (onTapFree) {
              null => null,
              final tap => (minute) => tap(column, minute),
            },
            onTapBlock: switch (onTapBlock) {
              null => null,
              final tap => (block) => tap(column, block),
            },
          ),
    ];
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
                          key: ValueKey(column.id),
                          width: columnWidth,
                          child: column.header,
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
                              key: ValueKey(column.id),
                              width: columnWidth,
                              child: ScheduleColumn(
                                shifts: column.shifts,
                                entries: column.entries,
                                blocks: column.blocks,
                                span: span,
                                nowMinute: showNow ? now : null,
                                pixelsPerMinute: _pixelsPerMinute,
                                onOpen: onOpen,
                                onTapFree: column.onTapFree,
                                onTapBlock: column.onTapBlock,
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

/// Una columna de la rejilla, sea de una profesional o de un espacio.
class _Lane {
  const _Lane({
    required this.id,
    required this.header,
    required this.shifts,
    required this.entries,
    required this.blocks,
    this.onTapFree,
    this.onTapBlock,
  });

  final String id;
  final Widget header;
  final List<MinuteSpan> shifts;
  final List<AgendaEntry> entries;
  final List<AgendaBlock> blocks;
  final ValueChanged<int>? onTapFree;
  final ValueChanged<AgendaBlock>? onTapBlock;
}

class _LaneHeader extends StatelessWidget {
  const _LaneHeader({
    required this.name,
    required this.count,
    required this.leading,
  });

  final String name;

  /// Cuántos servicios tiene ese día.
  final int count;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.mist)),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: text.titleMedium?.copyWith(fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l10n.agendaServices(count),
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

/// El color de un espacio, como en Ajustes; sin color, el neutro.
class _RoomDot extends StatelessWidget {
  const _RoomDot({required this.color});

  final int? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    return Container(
      width: 14,
      height: 14,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color == null ? AppColors.mist : Color(color),
        shape: BoxShape.circle,
      ),
    );
  }
}
