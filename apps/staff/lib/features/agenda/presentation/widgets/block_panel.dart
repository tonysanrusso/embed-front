import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/agenda_controller.dart';
import '../../domain/model/agenda_block.dart';
import '../../domain/model/agenda_column.dart';
import '../../domain/model/agenda_failure.dart';
import '../../domain/model/minute_span.dart';

/// Un bloqueo de la agenda de una profesional, a un lado de la agenda: uno nuevo, para un
/// rato en el que no puede atender (una reunión, una formación), o uno que ya está, para
/// verlo y quitarlo. No toca las citas que ya tenga en ese rato: lo dice, y se mueven
/// aparte.
class BlockPanel extends ConsumerStatefulWidget {
  const BlockPanel({
    required this.column,
    required this.dayText,
    required this.daySpan,
    required this.onClose,
    this.block,
    this.startMinute,
    super.key,
  }) : assert(
         (block == null) != (startMinute == null),
         'O es un bloqueo que ya está, o empieza uno nuevo a una hora',
       );

  /// La profesional, con lo que tiene ese día.
  final AgendaColumn column;

  /// El día que se ve, ya escrito.
  final String dayText;

  /// El tramo del día que enseña la agenda: un bloqueo no se sale de él.
  final MinuteSpan daySpan;

  /// El bloqueo que se ha tocado; `null` si es uno nuevo.
  final AgendaBlock? block;

  /// A qué hora empieza el nuevo: donde se ha tocado.
  final int? startMinute;
  final VoidCallback onClose;

  @override
  ConsumerState<BlockPanel> createState() => _BlockPanelState();
}

class _BlockPanelState extends ConsumerState<BlockPanel> {
  /// De cuánto en cuánto se mueve una hora, y lo que dura de entrada.
  static const _step = 15;
  static const _length = 60;

  late int _start =
      widget.startMinute ?? widget.block?.span.start ?? widget.daySpan.start;
  late int _end = (_start + _length).clamp(_start + _step, _latest);
  final _reason = TextEditingController();
  bool _busy = false;
  AgendaFailure? _failure;

  int get _latest => widget.daySpan.end;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<AgendaFailure?> Function(AgendaController) action,
  ) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final failure = await action(ref.read(agendaControllerProvider.notifier));
    if (!mounted) {
      return;
    }
    if (failure == null) {
      widget.onClose();
    } else {
      setState(() {
        _busy = false;
        _failure = failure;
      });
    }
  }

  void _add() => _run(
    (controller) => controller.addBlock(
      professionalId: widget.column.professional.id,
      startMinute: _start,
      endMinute: _end,
      reason: _reason.text.trim(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final block = widget.block;
    final failure = _failure;
    final about = '${widget.column.professional.fullName} · ${widget.dayText}';
    // Las citas que ya tiene en ese rato: siguen en pie.
    final wanted = MinuteSpan(_start, _end);
    final clashing = {
      for (final entry in widget.column.entries)
        if (entry.span.start < wanted.end && wanted.start < entry.span.end)
          entry.appointmentId,
    }.length;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: _busy ? null : widget.onClose,
            child: const ColoredBox(color: Color(0x33000000)),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Material(
            color: AppColors.white,
            child: SizedBox(
              width: 440,
              height: double.infinity,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      block == null ? l10n.blockNewTitle : block.reason,
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(about, style: muted),
                    const SizedBox(height: 18),
                    if (block != null)
                      Text(
                        l10n.timeRange(
                          clockText(block.span.start),
                          clockText(block.span.end),
                        ),
                        style: text.titleMedium,
                      )
                    else ...[
                      _TimeRow(
                        label: l10n.blockFrom,
                        minute: _start,
                        // Empieza antes de acabar.
                        earliest: widget.daySpan.start,
                        latest: _end - _step,
                        step: _step,
                        onChanged: _busy
                            ? null
                            : (minute) => setState(() => _start = minute),
                      ),
                      _TimeRow(
                        label: l10n.blockTo,
                        minute: _end,
                        earliest: _start + _step,
                        latest: _latest,
                        step: _step,
                        onChanged: _busy
                            ? null
                            : (minute) => setState(() => _end = minute),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _reason,
                        onChanged: (_) => setState(() {}),
                        maxLength: 300,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: l10n.blockReason,
                          hintText: l10n.blockReasonHint,
                          counterText: '',
                        ),
                      ),
                      if (clashing > 0) ...[
                        const SizedBox(height: 12),
                        NoticeBanner(
                          text: l10n.blockClashes(clashing),
                          blocking: false,
                        ),
                      ],
                    ],
                    if (failure != null) ...[
                      const SizedBox(height: 12),
                      NoticeBanner(
                        text: switch (failure.reason) {
                          AgendaFailureReason.unreachable =>
                            l10n.errorUnreachable,
                          AgendaFailureReason.centerSuspended =>
                            l10n.errorCenterSuspended,
                          AgendaFailureReason.outdated => l10n.blockGone,
                          _ => l10n.errorUnexpected,
                        },
                      ),
                    ],
                    const SizedBox(height: 20),
                    if (block == null)
                      FilledButton(
                        onPressed: _busy || _reason.text.trim().isEmpty
                            ? null
                            : _add,
                        child: Text(l10n.blockAdd),
                      )
                    else
                      OutlinedButton(
                        onPressed: _busy
                            ? null
                            : () => _run(
                                (controller) =>
                                    controller.removeBlock(block.id),
                              ),
                        child: Text(l10n.blockRemove),
                      ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy ? null : widget.onClose,
                      child: Text(
                        block == null ? l10n.cancel : l10n.blockClose,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Una hora que se adelanta o se retrasa de [step] en [step] minutos.
class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minute,
    required this.earliest,
    required this.latest,
    required this.step,
    required this.onChanged,
  });

  final String label;
  final int minute;
  final int earliest;
  final int latest;
  final int step;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final onChanged = this.onChanged;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.bodyLarge)),
          IconButton.outlined(
            onPressed: onChanged == null || minute - step < earliest
                ? null
                : () => onChanged(minute - step),
            tooltip: l10n.blockEarlier(label),
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 76,
            child: Text(
              clockText(minute),
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(
                color: AppColors.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton.outlined(
            onPressed: onChanged == null || minute + step > latest
                ? null
                : () => onChanged(minute + step),
            tooltip: l10n.blockLater(label),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
