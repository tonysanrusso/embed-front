import '../../../../l10n/app_localizations.dart';
import '../../domain/model/booking_offer.dart';

/// Lo que se dice de un día sin ninguna hora: que el centro no abre, y por qué, o que la
/// cita no cabe.
String noSlotsText(AppLocalizations l10n, BookingOffer offer) {
  final closed = offer.closed;
  if (closed == null) {
    return l10n.bookingNoSlots;
  }
  return switch ((closed.holiday, closed.occasion)) {
    (true, final name?) => l10n.bookingClosedHoliday(name),
    (false, final reason?) => l10n.bookingClosedBecause(reason),
    (_, null) => l10n.bookingClosedDay,
  };
}
