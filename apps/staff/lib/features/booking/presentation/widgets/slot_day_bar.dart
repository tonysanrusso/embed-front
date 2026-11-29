import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// El día en el que se buscan horas, y cómo pasar al anterior o al siguiente.
class SlotDayBar extends StatelessWidget {
  const SlotDayBar({
    required this.day,
    required this.canGoBack,
    required this.onShow,
    super.key,
  });

  final DateTime day;

  /// No se reserva en días que ya han pasado.
  final bool canGoBack;
  final ValueChanged<DateTime> onShow;

  DateTime _shifted(int days) =>
      DateTime.utc(day.year, day.month, day.day + days);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Row(
      children: [
        Expanded(child: Text(l10n.bookingSlotsTitle, style: text.labelSmall)),
        IconButton.outlined(
          onPressed: canGoBack ? () => onShow(_shifted(-1)) : null,
          tooltip: l10n.agendaPreviousDay,
          icon: const Icon(Icons.chevron_left),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            DateFormat.MMMEd(locale).format(day),
            style: text.titleMedium,
          ),
        ),
        IconButton.outlined(
          onPressed: () => onShow(_shifted(1)),
          tooltip: l10n.agendaNextDay,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
