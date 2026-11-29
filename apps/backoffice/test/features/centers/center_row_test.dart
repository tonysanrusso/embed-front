import 'package:embed_backoffice/features/centers/domain/model/center_row.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_status.dart';
import 'package:embed_backoffice/features/centers/domain/model/new_center.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 11, 21);

  CenterRow center(
    CenterStatus status, {
    DateTime? trialEndsOn,
    DateTime? paidUntil,
  }) => CenterRow(
    id: 'c',
    tradeName: 'Centro',
    status: status,
    ownerEmail: 'quien@centro.test',
    trialEndsOn: trialEndsOn,
    paidUntil: paidUntil,
  );

  group('hasta cuándo', () {
    test(
      'en prueba manda el fin de la prueba; si no, hasta cuándo ha pagado',
      () {
        final trialEnd = DateTime(2026, 12, 1);
        final paid = DateTime(2027, 1, 31);

        expect(
          center(
            CenterStatus.trial,
            trialEndsOn: trialEnd,
            paidUntil: paid,
          ).until,
          trialEnd,
        );
        for (final status in [
          CenterStatus.active,
          CenterStatus.suspended,
          CenterStatus.blocked,
        ]) {
          expect(
            center(status, trialEndsOn: trialEnd, paidUntil: paid).until,
            paid,
          );
        }
      },
    );

    test('los días que faltan se cuentan por días de calendario', () {
      expect(
        center(
          CenterStatus.trial,
          trialEndsOn: DateTime(2026, 11, 24),
        ).daysLeft(today),
        3,
      );
      expect(
        center(
          CenterStatus.active,
          paidUntil: DateTime(2026, 11, 10),
        ).daysLeft(today),
        -11,
      );
      expect(center(CenterStatus.active).daysLeft(today), isNull);
    });
  });

  group('pide atención', () {
    test('lo que vence en una semana o ya venció', () {
      expect(
        center(
          CenterStatus.trial,
          trialEndsOn: DateTime(2026, 11, 28),
        ).needsAttention(today),
        isTrue,
      );
      expect(
        center(
          CenterStatus.trial,
          trialEndsOn: DateTime(2026, 11, 29),
        ).needsAttention(today),
        isFalse,
      );
      expect(
        center(
          CenterStatus.active,
          paidUntil: DateTime(2026, 11, 10),
        ).needsAttention(today),
        isTrue,
      );
    });

    test('un centro sin fecha no', () {
      expect(center(CenterStatus.active).needsAttention(today), isFalse);
    });

    test('uno suspendido o bloqueado ya no: su estado ya lo dice', () {
      for (final status in [CenterStatus.suspended, CenterStatus.blocked]) {
        expect(
          center(
            status,
            paidUntil: DateTime(2026, 10, 31),
          ).needsAttention(today),
          isFalse,
        );
      }
    });
  });

  group('un alta', () {
    NewCenter draft({
      String tradeName = 'Barbería El Patio',
      String? countryCode = 'PE',
      String ownerName = 'Diego Ramos',
      String ownerEmail = 'diego@elpatio.test',
    }) => NewCenter(
      tradeName: tradeName,
      countryCode: countryCode,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
    );

    test('vale con nombre, país y quién lo lleva con su correo', () {
      expect(draft().valid, isTrue);
    });

    test('no vale si falta algo de eso', () {
      expect(draft(tradeName: '  ').valid, isFalse);
      expect(draft(countryCode: null).valid, isFalse);
      expect(draft(ownerName: '').valid, isFalse);
      expect(draft(ownerEmail: '').valid, isFalse);
    });

    test('no vale con un correo que no lo es', () {
      for (final email in [
        'diego',
        'diego@',
        'diego@elpatio',
        'di ego@elpatio.test',
      ]) {
        expect(draft(ownerEmail: email).valid, isFalse, reason: email);
      }
      expect(draft(ownerEmail: ' diego@elpatio.test ').valid, isTrue);
    });
  });
}
