import 'package:embed_staff/features/booking/domain/model/booking_offer.dart';
import 'package:embed_staff/features/booking/domain/model/closed_day.dart';
import 'package:embed_staff/features/booking/presentation/widgets/no_slots_text.dart';
import 'package:embed_staff/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lo que se dice de un día sin ninguna hora.
void main() {
  final l10n = AppLocalizationsEs();

  BookingOffer offer(ClosedDay? closed) => BookingOffer(
    currency: 'PEN',
    total: 0,
    deposit: 0,
    depositHoldHours: 24,
    walkInMaxWaitMinutes: 30,
    quotes: const [],
    slots: const [],
    closed: closed,
  );

  test('si el centro abre, es que la cita no cabe', () {
    expect(
      noSlotsText(l10n, offer(null)),
      'Ese día la cita no cabe a ninguna hora. Prueba otro día.',
    );
  });

  test('si no abre, se dice por qué', () {
    expect(
      noSlotsText(
        l10n,
        offer(const ClosedDay(holiday: true, occasion: 'Navidad')),
      ),
      'Ese día es feriado (Navidad) y el centro no abre. Prueba otro día.',
    );
    expect(
      noSlotsText(
        l10n,
        offer(const ClosedDay(holiday: false, occasion: 'Inventario')),
      ),
      'El centro cierra ese día: Inventario. Prueba otro día.',
    );
    // Un cierre sin motivo, o el día que la semana da por cerrado.
    expect(
      noSlotsText(l10n, offer(const ClosedDay(holiday: false))),
      'El centro no abre ese día. Prueba otro día.',
    );
  });
}
