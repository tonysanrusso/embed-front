import '../../../l10n/app_localizations.dart';
import '../domain/model/booking_failure.dart';

/// El texto con el que se explica por qué un paso de la reserva no ha salido.
String bookingFailureText(AppLocalizations l10n, BookingFailure failure) =>
    switch (failure.reason) {
      BookingFailureReason.unreachable => l10n.errorUnreachable,
      BookingFailureReason.slotGone => l10n.bookingGoneBody,
      BookingFailureReason.walkInNoLongerNow => l10n.walkInNoLongerNow,
      BookingFailureReason.outdated => l10n.bookingOutdated,
      BookingFailureReason.notMovable => l10n.moveNotMovable,
      BookingFailureReason.centerSuspended => l10n.errorCenterSuspended,
      BookingFailureReason.unexpected => l10n.errorUnexpected,
    };

/// Una duración como se dice en recepción: `45 min`, `1 h`, `1 h 45 min`.
String durationText(AppLocalizations l10n, int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) {
    return l10n.durationMinutes(rest);
  }
  return rest == 0
      ? l10n.durationHours(hours)
      : l10n.durationHoursMinutes(hours, rest);
}
