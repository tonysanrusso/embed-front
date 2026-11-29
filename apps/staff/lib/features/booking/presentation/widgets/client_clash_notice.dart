import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/booking_catalog.dart';
import '../../domain/model/booking_offer.dart';
import '../../domain/model/booking_slot.dart';

/// Si la hora elegida se cruza con otra cita de la misma clienta, lo dice: con quién y a qué
/// hora. No impide seguir: dos servicios a la vez, con dos personas, es algo que se hace.
class ClientClashNotice extends StatelessWidget {
  const ClientClashNotice({
    required this.offer,
    required this.slot,
    required this.catalog,
    super.key,
  });

  final BookingOffer offer;
  final BookingSlot slot;

  /// De donde salen los nombres de quien atiende.
  final BookingCatalog? catalog;

  @override
  Widget build(BuildContext context) {
    final clashes = offer.clashesWith(slot);
    if (clashes.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    String? nameOf(String id) => catalog?.professionals
        .where((professional) => professional.id == id)
        .firstOrNull
        ?.fullName;
    final when = [
      for (final clash in clashes)
        switch ([for (final id in clash.professionalIds) ?nameOf(id)]) {
          // Alguien que ya no atiende no sale en el catálogo: basta con la hora.
          [] => l10n.clientClashTime(
            clockText(clash.startMinute),
            clockText(clash.endMinute),
          ),
          final names => l10n.clientClashTimeWith(
            clockText(clash.startMinute),
            clockText(clash.endMinute),
            _spoken(l10n, names),
          ),
        },
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NoticeBanner(
        text: l10n.clientClash(_spoken(l10n, when)),
        blocking: false,
      ),
    );
  }

  /// «A», «A y B», «A, B y C».
  static String _spoken(AppLocalizations l10n, List<String> items) =>
      items.length < 2
      ? items.join()
      : l10n.listLast(items.take(items.length - 1).join(', '), items.last);
}
