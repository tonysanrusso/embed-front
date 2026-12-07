import 'package:embed_staff/features/settings/presentation/widgets/activity_text.dart';
import 'package:embed_staff/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cómo se dice cada acción del registro de actividad.
void main() {
  final l10n = AppLocalizationsEs();

  test('cada acción conocida tiene su frase', () {
    expect(activityText(l10n, 'CASH_SESSION_CLOSED'), 'Cierre de caja');
    expect(activityText(l10n, 'PIN_RESET'), 'PIN restablecido');
    expect(
      activityText(l10n, 'PAYMENT_METHODS_ORDERED'),
      'Métodos de pago reordenados',
    );
    expect(
      activityText(l10n, 'PAYMENT_METHOD_FEE_CHANGED'),
      'Comisión de un método de pago cambiada',
    );
    expect(activityText(l10n, 'SALE_VOIDED'), 'Venta anulada');
    expect(
      activityText(l10n, 'TICKET_PRINTER_CHANGED'),
      'Cambio en la impresora de tickets',
    );
  });

  test('una que la app no conoce se enseña con su código', () {
    expect(activityText(l10n, 'ALGO_NUEVO'), 'Otro cambio (ALGO_NUEVO)');
  });
}
