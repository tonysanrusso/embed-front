import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import 'package:embed_shared/ui/pickers/date_picker.dart';

import '../../../../l10n/app_localizations.dart';

/// Cuando la cita no cabe ese día: apuntar a la clienta en la lista de espera. Quién es,
/// qué quiere y con quién ya se sabe; aquí solo se dice entre qué días le vale.
class WaitlistOffer extends ConsumerStatefulWidget {
  const WaitlistOffer({
    required this.day,
    required this.firstDay,
    required this.about,
    required this.busy,
    required this.onAdd,
    super.key,
  });

  /// El día en el que no cabe: desde ese se le propone esperar.
  final DateTime day;

  /// Hoy en la sede: no se espera para antes.
  final DateTime firstDay;

  /// Para qué queda apuntada: «Limpieza facial con Carla Rojas».
  final String about;
  final bool busy;

  /// Apuntarla entre esos dos días.
  final void Function(DateTime from, DateTime to) onAdd;

  /// Cuántos días por delante se proponen de entrada.
  static const defaultSpanDays = 7;

  @override
  ConsumerState<WaitlistOffer> createState() => _WaitlistOfferState();
}

class _WaitlistOfferState extends ConsumerState<WaitlistOffer> {
  late DateTime _from = widget.day;
  late DateTime _to = DateTime(
    widget.day.year,
    widget.day.month,
    widget.day.day + WaitlistOffer.defaultSpanDays,
  );

  Future<void> _pick({required bool from}) async {
    final l10n = AppLocalizations.of(context);
    final picked = await ref.read(datePickerProvider)(
      context,
      title: from ? l10n.waitlistFrom : l10n.waitlistTo,
      initial: from ? _from : _to,
      first: from ? widget.firstDay : _from,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (from) {
        _from = picked;
        // El último día no puede quedar antes que el primero.
        if (_to.isBefore(picked)) {
          _to = picked;
        }
      } else {
        _to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    String day(DateTime day) => DateFormat.yMMMEd(locale).format(day);
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.waitlistOfferTitle, style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              l10n.waitlistOfferBody(widget.about),
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: widget.busy ? null : () => _pick(from: true),
                  child: Text(l10n.waitlistFromDay(day(_from))),
                ),
                OutlinedButton(
                  onPressed: widget.busy ? null : () => _pick(from: false),
                  child: Text(l10n.waitlistToDay(day(_to))),
                ),
                FilledButton(
                  onPressed: widget.busy
                      ? null
                      : () => widget.onAdd(_from, _to),
                  child: Text(l10n.waitlistAdd),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
