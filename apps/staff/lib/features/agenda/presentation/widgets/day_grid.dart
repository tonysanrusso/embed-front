import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/widgets/initials_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/agenda_block.dart';
import '../../domain/model/agenda_column.dart';
import '../../domain/model/agenda_day.dart';
import '../../domain/model/minute_span.dart';
import 'agenda_entry_card.dart';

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

  /// De cuánto en cuánto se redondea la hora de un toque en un rato libre.
  static const _tapStep = 15;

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
                            child: _HourGutter(
                              span: span,
                              nowMinute: showNow ? now : null,
                            ),
                          ),
                          for (final column in columns)
                            SizedBox(
                              key: ValueKey(column.professional.id),
                              width: columnWidth,
                              child: _ColumnBody(
                                column: column,
                                span: span,
                                nowMinute: showNow ? now : null,
                                onOpen: onOpen,
                                onTapFree: onTapFree,
                                onTapBlock: onTapBlock,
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

  static double _offset(int minute, MinuteSpan span) =>
      (minute - span.start) * _pixelsPerMinute;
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

class _HourGutter extends StatelessWidget {
  const _HourGutter({required this.span, required this.nowMinute});

  final MinuteSpan span;
  final int? nowMinute;

  @override
  Widget build(BuildContext context) {
    final now = nowMinute;
    return Stack(
      children: [
        if (now != null)
          Positioned(
            top: DayGrid._offset(now, span) - 10,
            left: 4,
            right: 4,
            height: 20,
            child: ExcludeSemantics(
              child: Container(
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.all(Radius.circular(999)),
                ),
                child: Text(
                  clockText(now),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        for (var minute = span.start; minute < span.end; minute += 60)
          Positioned(
            top:
                DayGrid._offset(minute, span) + (minute == span.start ? 4 : -8),
            right: 10,
            child: Text(
              clockText(minute),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.inkMuted,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}

class _ColumnBody extends StatelessWidget {
  const _ColumnBody({
    required this.column,
    required this.span,
    required this.nowMinute,
    required this.onOpen,
    required this.onTapFree,
    required this.onTapBlock,
  });

  final AgendaColumn column;
  final MinuteSpan span;
  final int? nowMinute;
  final ValueChanged<String> onOpen;
  final void Function(AgendaColumn column, int minute)? onTapFree;
  final void Function(AgendaColumn column, AgendaBlock block)? onTapBlock;

  /// Lo que queda fuera de sus turnos dentro del tramo visible.
  List<MinuteSpan> get _offShift {
    final gaps = <MinuteSpan>[];
    var cursor = span.start;
    for (final shift in column.shifts) {
      if (shift.start > cursor) {
        gaps.add(MinuteSpan(cursor, shift.start));
      }
      cursor = math.max(cursor, shift.end);
    }
    if (cursor < span.end) {
      gaps.add(MinuteSpan(cursor, span.end));
    }
    return gaps;
  }

  @override
  Widget build(BuildContext context) {
    final onTapFree = this.onTapFree;
    final onTapBlock = this.onTapBlock;
    final body = _body(onTapBlock);
    if (onTapFree == null) {
      return body;
    }
    // Un toque donde no hay cita ni bloqueo: las citas y los bloqueos recogen los suyos.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (tap) {
        final minute =
            span.start +
            (tap.localPosition.dy / DayGrid._pixelsPerMinute).floor();
        onTapFree(
          column,
          (minute - minute % DayGrid._tapStep).clamp(span.start, span.end),
        );
      },
      child: body,
    );
  }

  Widget _body(
    void Function(AgendaColumn column, AgendaBlock block)? onTapBlock,
  ) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(left: BorderSide(color: AppColors.mist)),
      ),
      child: Stack(
        children: [
          for (final gap in _offShift)
            Positioned(
              top: DayGrid._offset(gap.start, span),
              height: gap.length * DayGrid._pixelsPerMinute,
              left: 0,
              right: 0,
              child: const ColoredBox(color: AppColors.stone),
            ),
          for (var minute = span.start; minute <= span.end; minute += 60)
            Positioned(
              top: DayGrid._offset(minute, span),
              left: 0,
              right: 0,
              child: const ColoredBox(
                color: AppColors.mist,
                child: SizedBox(height: 1),
              ),
            ),
          for (final block in column.blocks)
            Positioned(
              top: DayGrid._offset(block.span.start, span),
              height: block.span.length * DayGrid._pixelsPerMinute,
              left: 0,
              right: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTapBlock == null
                    ? null
                    : () => onTapBlock(column, block),
                child: Container(
                  color: AppColors.mist,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(
                    block.reason,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.inkSoft,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          // La hora actual va por debajo de las citas, para no tachar su texto.
          if (nowMinute case final now?)
            Positioned(
              top: DayGrid._offset(now, span) - 0.75,
              left: 0,
              right: 0,
              child: const ColoredBox(
                color: AppColors.accent,
                child: SizedBox(height: 1.5),
              ),
            ),
          for (final entry in column.entries)
            Positioned(
              key: ValueKey(entry.lineId),
              top: DayGrid._offset(entry.span.start, span) + 2,
              height: math.max(
                entry.span.length * DayGrid._pixelsPerMinute - 4,
                26,
              ),
              left: 6,
              right: 6,
              child: AgendaEntryCard(
                entry: entry,
                pixelsPerMinute: DayGrid._pixelsPerMinute,
                onTap: () => onOpen(entry.appointmentId),
              ),
            ),
        ],
      ),
    );
  }
}
