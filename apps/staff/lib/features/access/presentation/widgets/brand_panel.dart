import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

/// Panel oscuro de la izquierda en las pantallas de acceso: el centro y la hora.
class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key, this.centerName});

  /// Nombre del centro, si ya se conoce; si no, el de la app.
  final String? centerName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      width: 400,
      color: AppColors.graphite,
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (centerName ?? l10n.appTitle).toUpperCase(),
            style: text.labelSmall?.copyWith(
              fontSize: 13,
              letterSpacing: 2.3,
              color: AppColors.onGraphiteMuted,
            ),
          ),
          const Expanded(
            child: Align(alignment: Alignment.centerLeft, child: _Clock()),
          ),
        ],
      ),
    );
  }
}

class _Clock extends StatefulWidget {
  const _Clock();

  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  late final Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      final now = DateTime.now();
      if (now.minute != _now.minute) {
        setState(() => _now = now);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormat.Hm(locale).format(_now),
          style: text.displayLarge?.copyWith(color: AppColors.stone),
        ),
        const SizedBox(height: 12),
        Text(
          DateFormat.MMMMEEEEd(locale).format(_now),
          style: text.bodyLarge?.copyWith(
            fontSize: 18,
            color: AppColors.onGraphiteMuted,
          ),
        ),
      ],
    );
  }
}
