import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/schedule_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/distinct_day.dart';
import '../../domain/model/settings_failure.dart';
import 'schedule_text.dart';
import 'settings_failure_text.dart';

/// Los feriados del país, de este año y del siguiente, y si el centro abre cada uno. Los
/// carga la plataforma; mientras el centro no diga otra cosa, un feriado es día cerrado.
class HolidaysCard extends ConsumerStatefulWidget {
  const HolidaysCard({required this.days, required this.onChanged, super.key});

  /// Los días distintos: un cierre o un horario propio mandan sobre el feriado.
  final DistinctDays days;

  /// Ha cambiado cuándo abre el centro.
  final VoidCallback onChanged;

  @override
  ConsumerState<HolidaysCard> createState() => _HolidaysCardState();
}

class _HolidaysCardState extends ConsumerState<HolidaysCard> {
  late int _year = widget.days.today.year;
  bool _busy = false;
  SettingsFailure? _failure;

  Future<void> _decide(Holiday holiday, bool open) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(scheduleEditorProvider).decideHoliday(holiday, open: open);
      widget.onChanged();
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final today = widget.days.today;
    final holidays = ref.watch(holidaysProvider(_year));
    final failure = _failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final year in [today.year, today.year + 1])
              OptionButton(
                label: '$year',
                selected: year == _year,
                pill: true,
                onTap: () => setState(() {
                  _year = year;
                  _failure = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (holidays.hasError && !holidays.hasValue)
          Row(
            children: [
              Expanded(child: Text(l10n.settingsLoadError, style: muted)),
              TextButton(
                onPressed: () => ref.invalidate(holidaysProvider(_year)),
                child: Text(l10n.retry),
              ),
            ],
          )
        else if (!holidays.hasValue)
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        else if (holidays.requireValue.isEmpty)
          Text(l10n.scheduleHolidaysNone(_year), style: muted)
        else
          for (final (index, holiday) in holidays.requireValue.indexed) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Builder(
                builder: (context) {
                  // Un cierre o un horario propio en esa fecha mandan sobre el feriado:
                  // entonces no hay nada que decidir aquí, y se dice qué manda.
                  final over = widget.days.over(holiday.day);
                  final past = holiday.day.isBefore(today);
                  return Row(
                    children: [
                      SizedBox(
                        width: 200,
                        child: Text(
                          dayLabel(locale, holiday.day),
                          style: text.titleMedium?.copyWith(
                            color: past ? AppColors.inkMuted : null,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(holiday.name, style: text.bodyLarge),
                      ),
                      const SizedBox(width: 12),
                      // Lo que cierra ya no cuenta para dar citas; lo que abre, sí.
                      if (over == null ? !holiday.open : over.closed)
                        StatusTag(
                          over == null
                              ? l10n.scheduleClosed
                              : l10n.scheduleHolidayByClosure,
                          tone: StatusTone.inactive,
                        )
                      else
                        StatusTag(
                          over == null
                              ? l10n.scheduleHolidayOpen(
                                  DateFormat.EEEE(locale).format(holiday.day),
                                )
                              : l10n.scheduleDistinctOpens(
                                  hoursLabel(over.slots),
                                ),
                          tone: StatusTone.info,
                        ),
                      const SizedBox(width: 12),
                      if (over == null)
                        Switch(
                          value: holiday.open,
                          // Lo que ya pasó no se decide.
                          onChanged: _busy || past
                              ? null
                              : (open) => _decide(holiday, open),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        if (failure != null) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
      ],
    );
  }
}
