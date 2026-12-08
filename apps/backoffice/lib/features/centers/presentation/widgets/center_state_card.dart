import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/option_tone.dart';
import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/today.dart';
import '../../../../core/ui/widgets/panel_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/center_editor.dart';
import '../../domain/model/center_data.dart';
import '../../domain/model/center_detail.dart';
import '../../domain/model/center_status.dart';
import '../../domain/model/centers_failure.dart';
import 'center_until.dart';
import 'centers_failure_text.dart';

/// En qué está el centro con la plataforma y hasta cuándo: sus fechas, que cambia
/// cualquiera del panel, y su estado, que solo cambia superadmin y siempre a mano.
class CenterStateCard extends ConsumerStatefulWidget {
  const CenterStateCard({
    required this.center,
    required this.superadmin,
    super.key,
  });

  final CenterDetail center;
  final bool superadmin;

  @override
  ConsumerState<CenterStateCard> createState() => _CenterStateCardState();
}

class _CenterStateCardState extends ConsumerState<CenterStateCard> {
  /// En qué orden se ofrecen los estados a los que se puede pasar.
  static const _targets = [
    CenterStatus.active,
    CenterStatus.suspended,
    CenterStatus.blocked,
    CenterStatus.trial,
  ];

  /// El estado al que se va a pasar, mientras se confirma.
  CenterStatus? _asking;
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() change, String fallback) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await change();
      if (mounted) {
        setState(() {
          _busy = false;
          _asking = null;
        });
      }
    } on CentersFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = centersFailureText(l10n, failure, fallback: fallback);
        });
      }
    }
  }

  Future<void> _save(CenterData data) {
    final fallback = AppLocalizations.of(context).centerDateError;
    return _run(
      () => ref.read(centerEditorProvider).save(widget.center.id, data),
      fallback,
    );
  }

  Future<void> _pickTrialEnd() async {
    final center = widget.center;
    final today = ref.read(todayProvider);
    final current = center.trialEndsOn;
    final picked = await ref.read(datePickerProvider)(
      context,
      title: AppLocalizations.of(context).centerTrialEnds,
      // Una prueba ya acabada se alarga desde hoy.
      initial: current == null || current.isBefore(today) ? today : current,
      first: today,
    );
    if (picked != null && mounted) {
      await _save(CenterData.of(center).endingTrialOn(picked));
    }
  }

  Future<void> _pickPaidUntil() async {
    final center = widget.center;
    final today = ref.read(todayProvider);
    // Se puede apuntar un pago ya vencido, pero no de hace más de un año.
    final first = DateTime(today.year - 1, today.month, today.day);
    final current = center.paidUntil;
    final picked = await ref.read(datePickerProvider)(
      context,
      title: AppLocalizations.of(context).centerPaidUntil,
      initial: current == null
          ? today
          : current.isBefore(first)
          ? first
          : current,
      first: first,
    );
    if (picked != null && mounted) {
      await _save(CenterData.of(center).paidUntilDay(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final dates = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final center = widget.center;
    final today = ref.watch(todayProvider);
    final asking = _asking;
    final error = _error;

    String day(DateTime? date) =>
        date == null ? l10n.centerNoDate : dates.format(date);

    String action(CenterStatus target) => switch (target) {
      CenterStatus.active => l10n.centerActivate,
      CenterStatus.suspended => l10n.centerSuspend,
      CenterStatus.blocked => l10n.centerBlock,
      CenterStatus.trial => l10n.centerBackToTrial,
    };

    Widget button(CenterStatus target) {
      final ask = _busy
          ? null
          : () => setState(() {
              _asking = target;
              _error = null;
            });
      final label = Text(action(target));
      return switch (target) {
        CenterStatus.active => FilledButton(onPressed: ask, child: label),
        CenterStatus.suspended => OutlinedButton(onPressed: ask, child: label),
        CenterStatus.blocked => TextButton(
          onPressed: ask,
          style: OptionTone.danger,
          child: label,
        ),
        CenterStatus.trial => TextButton(onPressed: ask, child: label),
      };
    }

    return PanelCard(
      title: l10n.centerStateTitle,
      children: [
        if (asking != null) ...[
          Text(switch (asking) {
            CenterStatus.active => l10n.centerActivateAsk(center.tradeName),
            CenterStatus.suspended => l10n.centerSuspendAsk(center.tradeName),
            CenterStatus.blocked => l10n.centerBlockAsk(center.tradeName),
            CenterStatus.trial => l10n.centerBackToTrialAsk(center.tradeName),
          }, style: text.titleMedium),
          const SizedBox(height: 6),
          Text(switch (asking) {
            CenterStatus.active => l10n.centerActivateAbout,
            CenterStatus.suspended => l10n.centerSuspendAbout,
            CenterStatus.blocked => l10n.centerBlockAbout,
            CenterStatus.trial => l10n.centerBackToTrialAbout(
              day(center.trialEndsOn),
            ),
          }, style: muted),
          if (error != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: error),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _asking = null;
                        _error = null;
                      }),
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => ref
                            .read(centerEditorProvider)
                            .changeStatus(center.id, asking),
                        l10n.centerStateError,
                      ),
                child: Text(action(asking)),
              ),
            ],
          ),
        ] else ...[
          Text(switch (center.status) {
            CenterStatus.trial || CenterStatus.active => l10n.centerStateFull,
            CenterStatus.suspended => l10n.centerStateSuspended,
            CenterStatus.blocked => l10n.centerStateBlocked,
          }, style: text.bodyLarge?.copyWith(color: AppColors.ink)),
          if (center.until != null)
            // Lo que pide atención lleva su etiqueta, como en la lista.
            CenterUntil(
              center: center,
              today: today,
              dates: dates,
              style: muted,
            ),
          const SizedBox(height: 10),
          if (center.status == CenterStatus.trial)
            FactRow(
              label: l10n.centerTrialEnds,
              value: day(center.trialEndsOn),
              action: TextButton(
                onPressed: _busy ? null : _pickTrialEnd,
                child: Text(l10n.dateChange),
              ),
            ),
          FactRow(
            label: l10n.centerPaidUntil,
            value: day(center.paidUntil),
            valueColor: center.paidUntil == null ? AppColors.inkMuted : null,
            action: Row(
              spacing: 8,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (center.paidUntil != null)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _save(CenterData.of(center).paidUntilDay(null)),
                    child: Text(l10n.dateClear),
                  ),
                TextButton(
                  onPressed: _busy ? null : _pickPaidUntil,
                  child: Text(
                    center.paidUntil == null ? l10n.datePick : l10n.dateChange,
                  ),
                ),
              ],
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            NoticeBanner(text: error),
          ],
          const SizedBox(height: 14),
          if (widget.superadmin)
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final target in _targets)
                  // A prueba solo se vuelve si conserva cuándo acaba.
                  if (target != center.status &&
                      (target != CenterStatus.trial ||
                          center.trialEndsOn != null))
                    button(target),
              ],
            )
          else
            Text(l10n.centerStateSuperadminOnly, style: muted),
        ],
      ],
    );
  }
}
