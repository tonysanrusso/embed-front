import 'dart:math' as math;

import 'package:embed_shared/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/clock_text.dart';
import '../../domain/model/agenda_block.dart';
import '../../domain/model/agenda_entry.dart';
import '../../domain/model/minute_span.dart';
import 'agenda_entry_card.dart';

// Las piezas con las que se pinta una rejilla de la agenda. Las comparten la vista del
// día, con una columna por profesional, y la de la semana, con una por día.

/// La columna de las horas, a la izquierda de una rejilla de la agenda.
class HourGutter extends StatelessWidget {
  const HourGutter({
    required this.span,
    required this.nowMinute,
    required this.pixelsPerMinute,
    super.key,
  });

  final MinuteSpan span;

  /// La hora actual, si se ve el día de hoy: se marca con su hora.
  final int? nowMinute;
  final double pixelsPerMinute;

  double _offset(int minute) => (minute - span.start) * pixelsPerMinute;

  @override
  Widget build(BuildContext context) {
    final now = nowMinute;
    return Stack(
      children: [
        if (now != null)
          Positioned(
            top: _offset(now) - 10,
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
            top: _offset(minute) + (minute == span.start ? 4 : -8),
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

/// Una columna de una rejilla de la agenda, con el tiempo hacia abajo: los turnos de
/// alguien, sus citas y sus bloqueos. En la vista del día es la de una profesional; en la
/// de la semana, la de un día suyo.
class ScheduleColumn extends StatelessWidget {
  const ScheduleColumn({
    required this.shifts,
    required this.entries,
    required this.blocks,
    required this.span,
    required this.nowMinute,
    required this.pixelsPerMinute,
    required this.onOpen,
    required this.onTapFree,
    required this.onTapBlock,
    super.key,
  });

  /// De cuánto en cuánto se redondea la hora de un toque en un rato libre.
  static const _tapStep = 15;

  /// Tramos en los que está en turno; fuera de ellos, la columna va sombreada.
  final List<MinuteSpan> shifts;
  final List<AgendaEntry> entries;
  final List<AgendaBlock> blocks;

  /// El tramo que se pinta.
  final MinuteSpan span;

  /// La hora actual, si la columna es de hoy.
  final int? nowMinute;
  final double pixelsPerMinute;

  /// Se ha tocado un servicio: abre el detalle de su cita, por su identificador.
  final ValueChanged<String> onOpen;

  /// Se ha tocado un rato sin nada, a esa hora; `null` si ahí no se hace nada.
  final ValueChanged<int>? onTapFree;

  /// Se ha tocado un bloqueo; `null` si quien mira no los lleva.
  final ValueChanged<AgendaBlock>? onTapBlock;

  double _offset(int minute) => (minute - span.start) * pixelsPerMinute;

  /// Lo que queda fuera de sus turnos dentro del tramo visible.
  List<MinuteSpan> get _offShift {
    final gaps = <MinuteSpan>[];
    var cursor = span.start;
    for (final shift in shifts) {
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
    final body = _body();
    if (onTapFree == null) {
      return body;
    }
    // Un toque donde no hay cita ni bloqueo: las citas y los bloqueos recogen los suyos.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (tap) {
        final minute =
            span.start + (tap.localPosition.dy / pixelsPerMinute).floor();
        onTapFree((minute - minute % _tapStep).clamp(span.start, span.end));
      },
      child: body,
    );
  }

  Widget _body() {
    final onTapBlock = this.onTapBlock;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(left: BorderSide(color: AppColors.mist)),
      ),
      child: Stack(
        children: [
          for (final gap in _offShift)
            Positioned(
              top: _offset(gap.start),
              height: gap.length * pixelsPerMinute,
              left: 0,
              right: 0,
              child: const ColoredBox(color: AppColors.stone),
            ),
          for (var minute = span.start; minute <= span.end; minute += 60)
            Positioned(
              top: _offset(minute),
              left: 0,
              right: 0,
              child: const ColoredBox(
                color: AppColors.mist,
                child: SizedBox(height: 1),
              ),
            ),
          for (final block in blocks)
            Positioned(
              top: _offset(block.span.start),
              height: block.span.length * pixelsPerMinute,
              left: 0,
              right: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTapBlock == null ? null : () => onTapBlock(block),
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
              top: _offset(now) - 0.75,
              left: 0,
              right: 0,
              child: const ColoredBox(
                color: AppColors.accent,
                child: SizedBox(height: 1.5),
              ),
            ),
          for (final entry in entries)
            Positioned(
              key: ValueKey(entry.lineId),
              top: _offset(entry.span.start) + 2,
              height: math.max(entry.span.length * pixelsPerMinute - 4, 26),
              left: 6,
              right: 6,
              child: AgendaEntryCard(
                entry: entry,
                pixelsPerMinute: pixelsPerMinute,
                onTap: () => onOpen(entry.appointmentId),
              ),
            ),
        ],
      ),
    );
  }
}
