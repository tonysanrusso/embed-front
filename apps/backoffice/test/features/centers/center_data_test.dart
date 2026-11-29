import 'package:embed_backoffice/features/centers/domain/model/center_data.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_detail.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_status.dart';
import 'package:embed_backoffice/features/centers/presentation/widgets/money_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final center = CenterDetail(
    id: 'c',
    tradeName: 'Centro',
    status: CenterStatus.trial,
    countryCode: 'PE',
    currency: 'PEN',
    locale: 'es-PE',
    createdOn: DateTime(2026, 11, 12),
    trialEndsOn: DateTime(2026, 12, 1),
    paidUntil: DateTime(2027, 1, 31),
    ownerEmail: 'quien@centro.test',
    billingMode: BillingMode.external,
    modules: const {},
  );

  group('lo que el panel cambia de un centro', () {
    test('parte de lo que el centro tiene, y lo que no tiene queda vacío', () {
      final data = CenterData.of(center);

      expect(data.tradeName, 'Centro');
      expect(data.ownerName, '');
      expect(data.ownerPhone, '');
      expect(data.notes, '');
      expect(data.trialEndsOn, DateTime(2026, 12, 1));
      expect(data.paidUntil, DateTime(2027, 1, 31));
      // Sin nombre de quien lo lleva no se puede guardar.
      expect(data.valid, isFalse);
    });

    test('cambiar una fecha o el correo deja lo demás como estaba', () {
      final data = CenterData.of(center);

      final longer = data.endingTrialOn(DateTime(2026, 12, 15));
      expect(longer.trialEndsOn, DateTime(2026, 12, 15));
      expect(longer.paidUntil, DateTime(2027, 1, 31));

      final unpaid = data.paidUntilDay(null);
      expect(unpaid.paidUntil, isNull);
      expect(unpaid.trialEndsOn, DateTime(2026, 12, 1));

      final moved = data.contactingAt('otra@centro.test');
      expect(moved.ownerEmail, 'otra@centro.test');
      expect(moved.tradeName, 'Centro');
      expect(moved.paidUntil, DateTime(2027, 1, 31));
    });

    test('pide nombre, a quién se llama y un correo que valga', () {
      CenterData data({
        String tradeName = 'Centro',
        String ownerName = 'Quien',
        String ownerEmail = 'quien@centro.test',
      }) => CenterData(
        tradeName: tradeName,
        ownerName: ownerName,
        ownerEmail: ownerEmail,
      );

      expect(data().valid, isTrue);
      expect(data(tradeName: '  ').valid, isFalse);
      expect(data(ownerName: '').valid, isFalse);
      expect(data(ownerEmail: 'quien@centro').valid, isFalse);
      expect(data(ownerEmail: ' quien@centro.test ').valid, isTrue);
    });
  });

  group('el dinero de un centro', () {
    test('se escribe como en su país', () {
      // Perú: `intl` no trae su forma de escribir los números.
      expect(
        moneyText(12480, currency: 'PEN', locale: 'es-PE'),
        'S/ 12,480.00',
      );
      expect(
        moneyText(12480.5, currency: 'EUR', locale: 'es-ES'),
        '12.480,50 €',
      );
      expect(moneyText(0, currency: 'MXN', locale: 'es-MX'), r'$0.00');
    });
  });
}
