import 'package:embed_staff/features/agenda/domain/model/day_opening.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:embed_staff/features/agenda/presentation/widgets/day_notice.dart';
import 'package:embed_staff/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lo que la agenda dice de un día que no es corriente.
void main() {
  final l10n = AppLocalizationsEs();
  const morning = MinuteSpan(9 * 60, 14 * 60);

  test('de un día corriente no se dice nada', () {
    expect(
      dayNotice(
        l10n,
        const DayOpening(
          kind: DayOpeningKind.open,
          hours: [MinuteSpan(9 * 60, 20 * 60)],
        ),
      ),
      isNull,
    );
  });

  test('un cierre se dice con su motivo, si lo tiene', () {
    expect(
      dayNotice(
        l10n,
        const DayOpening(kind: DayOpeningKind.closure, occasion: 'Inventario'),
      ),
      'El centro cierra este día: Inventario.',
    );
    expect(
      dayNotice(l10n, const DayOpening(kind: DayOpeningKind.closure)),
      'El centro cierra este día.',
    );
  });

  test('un feriado se nombra, abra o no', () {
    expect(
      dayNotice(
        l10n,
        const DayOpening(kind: DayOpeningKind.holiday, occasion: 'Navidad'),
      ),
      'Feriado: Navidad. El centro no abre.',
    );
    expect(
      dayNotice(
        l10n,
        const DayOpening(
          kind: DayOpeningKind.open,
          hours: [MinuteSpan(9 * 60, 20 * 60)],
          occasion: 'Fiestas Patrias',
        ),
      ),
      'Feriado: Fiestas Patrias. El centro abre.',
    );
  });

  test('el día que la semana da por cerrado', () {
    expect(
      dayNotice(l10n, const DayOpening(kind: DayOpeningKind.closed)),
      'El centro no abre este día.',
    );
  });

  test('un horario propio se dice con sus horas y su motivo', () {
    expect(
      dayNotice(
        l10n,
        const DayOpening(
          kind: DayOpeningKind.open,
          hours: [morning],
          ownHours: true,
          occasion: 'Nochebuena',
        ),
      ),
      'Horario especial, de 9:00 a 14:00: Nochebuena.',
    );
    // Partido, y sin motivo.
    expect(
      dayNotice(
        l10n,
        const DayOpening(
          kind: DayOpeningKind.open,
          hours: [morning, MinuteSpan(16 * 60, 19 * 60 + 30)],
          ownHours: true,
        ),
      ),
      'Horario especial, de 9:00 a 14:00 y de 16:00 a 19:30.',
    );
  });
}
