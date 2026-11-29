import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/widgets/flow_top_bar.dart';
import '../../../core/ui/widgets/folded_section.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../l10n/app_localizations.dart';
import '../application/booking_ports.dart';
import '../domain/model/booking_failure.dart';
import '../domain/model/waitlist_entry.dart';
import 'booking_messages.dart';

/// La lista de espera: quién espera un hueco, para qué y entre qué días, la que lleva más
/// tiempo primero. A cada una se le reserva una cita o se la quita de la lista. Las que ya
/// pasaron su último día no se quitan solas, que puede que aún quieran la cita: quedan
/// aparte, plegadas al final, para llamarlas o quitarlas.
class WaitlistScreen extends ConsumerStatefulWidget {
  const WaitlistScreen({
    required this.today,
    required this.onClose,
    required this.onBook,
    this.fitting,
    super.key,
  });

  /// Hoy en la sede; `null` mientras no se sabe, y entonces ninguna se da por pasada.
  final DateTime? today;

  /// Se ha liberado un hueco: de entrada solo salen estas, que son las que encajan en él,
  /// con [FittingSlot.when] diciendo cuál es.
  final FittingSlot? fitting;

  final VoidCallback onClose;

  /// Abre la reserva de una cita para esa clienta.
  final ValueChanged<WaitlistEntry> onBook;

  @override
  ConsumerState<WaitlistScreen> createState() => _WaitlistScreenState();
}

/// Un hueco que se ha liberado y quiénes de la lista de espera encajan en él.
typedef FittingSlot = ({String when, Set<String> ids});

class _WaitlistScreenState extends ConsumerState<WaitlistScreen> {
  /// Se ha pedido ver la lista entera, no solo quienes encajan en el hueco.
  bool _everyone = false;

  /// La entrada que se ha pedido quitar y falta confirmarlo.
  String? _confirming;
  bool _busy = false;
  BookingFailure? _failure;

  Future<void> _remove(WaitlistEntry entry) async {
    setState(() {
      _busy = true;
      _failure = null;
      _confirming = null;
    });
    try {
      await ref.read(bookingGatewayProvider).stopWaiting(entry.id);
      ref.invalidate(waitlistProvider);
      // Hasta que no se ve cómo ha quedado no se deja seguir.
      await ref.read(waitlistProvider.future);
    } on BookingFailure catch (failure) {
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
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final waitlist = ref.watch(waitlistProvider);
    final failure = _failure;
    String day(DateTime day) => DateFormat.yMMMd(locale).format(day);
    final fitting = _everyone ? null : widget.fitting;
    final today = widget.today;
    bool passed(WaitlistEntry entry) => today != null && entry.passedBy(today);
    // Con un hueco liberado, solo quienes encajan en él y siguen esperando. Las que ya
    // pasaron su fecha no encajan en ninguno: van aparte.
    final shown = [
      for (final entry in waitlist.value ?? const <WaitlistEntry>[])
        if (!passed(entry) &&
            (fitting == null || fitting.ids.contains(entry.id)))
          entry,
    ];
    final past = [
      if (fitting == null)
        for (final entry in waitlist.value ?? const <WaitlistEntry>[])
          if (passed(entry)) entry,
    ];

    Widget row(WaitlistEntry entry) {
      final confirming = _confirming == entry.id;
      final sameDay = entry.from == entry.to;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.client.fullName} · ${entry.client.phone}',
                            style: text.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              entry.serviceName ?? l10n.waitlistServiceGone,
                              switch (entry.professionalName) {
                                final name? => l10n.waitlistWith(name),
                                null => l10n.waitlistWithAnyone,
                              },
                            ].join(' · '),
                            style: text.bodyMedium,
                          ),
                          Text(
                            [
                              sameDay
                                  ? l10n.waitlistOnDay(day(entry.from))
                                  : l10n.waitlistBetween(
                                      day(entry.from),
                                      day(entry.to),
                                    ),
                              if (entry.notes case final notes?)
                                l10n.waitlistNote(notes),
                            ].join(' · '),
                            style: muted,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (!confirming) ...[
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _confirming = entry.id;
                                _failure = null;
                              }),
                        child: Text(l10n.waitlistRemove),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _busy ? null : () => widget.onBook(entry),
                        child: Text(l10n.waitlistBook),
                      ),
                    ],
                  ],
                ),
                if (confirming) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.waitlistRemoveConfirm,
                          style: text.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _confirming = null),
                        child: Text(l10n.cancel),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => _remove(entry),
                        child: Text(l10n.waitlistRemove),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: AppColors.stone,
      child: Column(
        children: [
          FlowTopBar(
            icon: Icons.close,
            tooltip: l10n.waitlistClose,
            onPressed: widget.onClose,
            title: l10n.waitlistTitle,
            about: waitlist.hasValue ? l10n.waitlistCount(shown.length) : '',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(40, 24, 40, 28),
              children: [
                if (waitlist.hasError)
                  Row(
                    children: [
                      Expanded(
                        child: Text(l10n.waitlistLoadError, style: muted),
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(waitlistProvider),
                        child: Text(l10n.retry),
                      ),
                    ],
                  )
                else if (!waitlist.hasValue)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  if (fitting != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.waitlistFittingOnly(fitting.when),
                            style: text.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _everyone = true),
                          child: Text(l10n.waitlistSeeAll),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (shown.isEmpty)
                    Text(
                      fitting == null
                          ? l10n.waitlistEmpty
                          : l10n.waitlistNobodyFits,
                      style: text.bodyLarge,
                    ),
                  if (failure != null) ...[
                    NoticeBanner(text: bookingFailureText(l10n, failure)),
                    const SizedBox(height: 12),
                  ],
                  for (final entry in shown) row(entry),
                  if (past.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    FoldedSection(
                      title: l10n.waitlistPastCount(past.length),
                      children: [for (final entry in past) row(entry)],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
