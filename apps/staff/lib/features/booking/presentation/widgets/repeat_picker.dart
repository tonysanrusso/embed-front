import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/booking_series.dart';

/// Si la cita se repite, y cómo: cada cuántas semanas y cuántas veces. Dice hasta cuándo
/// llega la serie, para que se vea lo que se va a reservar.
class RepeatPicker extends StatelessWidget {
  const RepeatPicker({
    required this.repeat,
    required this.day,
    required this.onChanged,
    super.key,
  });

  /// De entrada: un tratamiento de seis sesiones, una al mes.
  static const _start = Repeat(everyWeeks: 4, occurrences: 6);

  /// Cómo se repite; `null` si es una sola cita.
  final Repeat? repeat;

  /// El día de la primera cita.
  final DateTime day;

  /// `null` si no se puede cambiar.
  final ValueChanged<Repeat?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final repeat = this.repeat;
    final onChanged = this.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.repeatTitle, style: text.titleMedium)),
            Switch(
              value: repeat != null,
              onChanged: onChanged == null
                  ? null
                  : (on) => onChanged(on ? _start : null),
            ),
          ],
        ),
        if (repeat != null) ...[
          _Stepper(
            label: l10n.repeatEveryWeeks,
            value: repeat.everyWeeks,
            min: 1,
            max: Repeat.maxWeeks,
            onChanged: onChanged == null
                ? null
                : (weeks) => onChanged(
                    Repeat(everyWeeks: weeks, occurrences: repeat.occurrences),
                  ),
          ),
          _Stepper(
            label: l10n.repeatOccurrences,
            value: repeat.occurrences,
            min: Repeat.minOccurrences,
            max: Repeat.maxOccurrences,
            onChanged: onChanged == null
                ? null
                : (times) => onChanged(
                    Repeat(everyWeeks: repeat.everyWeeks, occurrences: times),
                  ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.repeatUntil(
              repeat.everyWeeks,
              DateFormat.yMMMMEEEEd(locale).format(repeat.lastDay(day)),
            ),
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// Un número que se sube y se baja de uno en uno.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final onChanged = this.onChanged;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.bodyMedium)),
          IconButton.outlined(
            onPressed: onChanged == null || value <= min
                ? null
                : () => onChanged(value - 1),
            tooltip: l10n.repeatLess(label),
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(
                color: AppColors.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton.outlined(
            onPressed: onChanged == null || value >= max
                ? null
                : () => onChanged(value + 1),
            tooltip: l10n.repeatMore(label),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
