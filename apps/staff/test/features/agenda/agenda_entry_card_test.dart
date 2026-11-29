import 'package:embed_staff/features/agenda/domain/model/agenda_entry.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry_state.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:embed_staff/features/agenda/presentation/widgets/agenda_entry_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgets(
    'una cita corta cabe en lo mínimo que mide su tarjeta, con su etiqueta',
    (tester) async {
      // Lo mínimo de la rejilla (26 px), y una de 15 minutos o una terminada antes de su hora.
      for (final length in [0, 15]) {
        for (final state in AgendaEntryState.values) {
          await tester.pumpWidget(
            inApp(
              Center(
                child: SizedBox(
                  width: 220,
                  height: 26,
                  child: AgendaEntryCard(
                    entry: AgendaEntry(
                      appointmentId: 'cita',
                      lineId: 'linea',
                      span: MinuteSpan(15 * 60, 15 * 60 + length),
                      serviceName: 'Nkj',
                      clientName: 'Bdbhd Jejejje',
                      state: state,
                    ),
                    pixelsPerMinute: 110 / 60,
                    onTap: () {},
                  ),
                ),
              ),
            ),
          );
          // Si algo no cabe, Flutter lo avisa como excepción («overflowed»).
          expect(tester.takeException(), isNull, reason: '$state, $length min');
        }
      }
    },
  );
}
