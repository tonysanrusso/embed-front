import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_column.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_day.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry_state.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/day_opening.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:embed_staff/features/agenda/domain/model/photo_moment.dart';
import 'package:embed_staff/features/agenda/domain/model/professional.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_flow.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_step.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('estado de un servicio en la agenda', () {
    AgendaEntryState stateOf(
      VisitStatus visit,
      LineStatus line, [
      PaymentStatus payment = PaymentStatus.unpaid,
    ]) => AgendaEntryState.of(visit: visit, line: line, payment: payment);

    test('antes de empezar, manda el estado de la visita', () {
      expect(
        stateOf(VisitStatus.pendingDeposit, LineStatus.pending),
        AgendaEntryState.pendingDeposit,
      );
      expect(
        stateOf(VisitStatus.booked, LineStatus.pending),
        AgendaEntryState.booked,
      );
      expect(
        stateOf(VisitStatus.confirmed, LineStatus.pending),
        AgendaEntryState.confirmed,
      );
      expect(
        stateOf(VisitStatus.arrived, LineStatus.pending),
        AgendaEntryState.arrived,
      );
    });

    test('en el centro y sin su consentimiento firmado, falta la firma', () {
      AgendaEntryState awaiting(VisitStatus visit, LineStatus line) =>
          AgendaEntryState.of(
            visit: visit,
            line: line,
            payment: PaymentStatus.unpaid,
            awaitsConsent: true,
          );

      expect(
        awaiting(VisitStatus.arrived, LineStatus.pending),
        AgendaEntryState.toSign,
      );
      // Con otro servicio de la visita en marcha, a este le sigue faltando.
      expect(
        awaiting(VisitStatus.inProgress, LineStatus.pending),
        AgendaEntryState.toSign,
      );
      // Antes de llegar no: qué firma se decide entonces.
      expect(
        awaiting(VisitStatus.confirmed, LineStatus.pending),
        AgendaEntryState.confirmed,
      );
      // Y uno que ya ha empezado es que la tiene.
      expect(
        awaiting(VisitStatus.inProgress, LineStatus.inProgress),
        AgendaEntryState.inProgress,
      );
    });

    test('con otro servicio de la cita ya en marcha, este sigue esperando', () {
      expect(
        stateOf(VisitStatus.inProgress, LineStatus.pending),
        AgendaEntryState.arrived,
      );
    });

    test('un servicio en marcha lo dice aunque la cita esté pagada', () {
      expect(
        stateOf(
          VisitStatus.inProgress,
          LineStatus.inProgress,
          PaymentStatus.paid,
        ),
        AgendaEntryState.inProgress,
      );
    });

    test(
      'un servicio terminado queda por cobrar hasta que se paga la cita',
      () {
        expect(
          stateOf(VisitStatus.completed, LineStatus.completed),
          AgendaEntryState.toCharge,
        );
        expect(
          stateOf(
            VisitStatus.completed,
            LineStatus.completed,
            PaymentStatus.depositPaid,
          ),
          AgendaEntryState.toCharge,
        );
        expect(
          stateOf(
            VisitStatus.completed,
            LineStatus.completed,
            PaymentStatus.paid,
          ),
          AgendaEntryState.done,
        );
      },
    );

    test('un servicio no realizado lo sigue siendo', () {
      expect(
        stateOf(
          VisitStatus.completed,
          LineStatus.notPerformed,
          PaymentStatus.paid,
        ),
        AgendaEntryState.notPerformed,
      );
    });
  });

  group('tramo visible de un día', () {
    AgendaColumn column({
      List<MinuteSpan> shifts = const [],
      MinuteSpan? entry,
    }) => AgendaColumn(
      professional: const Professional(id: 'p', fullName: 'Profesional'),
      shifts: shifts,
      entries: [
        if (entry != null)
          AgendaEntry(
            appointmentId: 'c',
            lineId: 'l',
            span: entry,
            serviceName: 'Servicio',
            state: AgendaEntryState.booked,
          ),
      ],
      blocks: const [],
    );

    test('sin nada que pintar va de 9:00 a 18:00', () {
      const empty = <AgendaColumn>[];
      expect(
        const AgendaDay(
          opening: DayOpening(kind: DayOpeningKind.closed),
          columns: empty,
          appointments: [],
        ).visibleSpan,
        const MinuteSpan(9 * 60, 18 * 60),
      );
    });

    test('abarca la apertura y lo que se salga de ella, en horas enteras', () {
      final schedule = AgendaDay(
        // Horario partido: cuenta desde que abre el primer tramo hasta que cierra el último.
        opening: const DayOpening(
          kind: DayOpeningKind.open,
          hours: [MinuteSpan(9 * 60, 13 * 60), MinuteSpan(15 * 60, 20 * 60)],
        ),
        columns: [
          column(
            shifts: const [MinuteSpan(8 * 60 + 30, 15 * 60)],
            entry: const MinuteSpan(19 * 60 + 30, 20 * 60 + 15),
          ),
        ],
        appointments: const [],
      );

      expect(schedule.visibleSpan, const MinuteSpan(8 * 60, 21 * 60));
    });
  });

  group('lo que se puede hacer con una cita', () {
    AgendaAppointment at(VisitStatus visit) => AgendaAppointment(
      id: 'c',
      visit: visit,
      payment: PaymentStatus.unpaid,
      span: const MinuteSpan(10 * 60, 11 * 60),
      currency: 'PEN',
      total: 65,
      deposit: 0,
      services: const [],
    );

    test(
      'se confirma solo la reservada; llega la reservada o la confirmada',
      () {
        expect(at(VisitStatus.booked).canConfirm, isTrue);
        expect(at(VisitStatus.confirmed).canConfirm, isFalse);
        expect(at(VisitStatus.booked).canArrive, isTrue);
        expect(at(VisitStatus.confirmed).canArrive, isTrue);
        expect(at(VisitStatus.arrived).canArrive, isFalse);
      },
    );

    test(
      'la que espera su adelanto se cancela, pero no llega hasta cobrarlo',
      () {
        final pending = at(VisitStatus.pendingDeposit);
        expect(pending.awaitsDeposit, isTrue);
        expect(pending.canArrive, isFalse);
        expect(pending.canCancel, isTrue);
      },
    );

    test('una clienta que ya llegó no cancela', () {
      expect(at(VisitStatus.arrived).canCancel, isFalse);
      expect(at(VisitStatus.inProgress).canCancel, isFalse);
      expect(at(VisitStatus.completed).canCancel, isFalse);
    });
  });

  group('las fotos de una sesión', () {
    VisitStep step(
      VisitStepKind kind, {
      String? lineId,
      VisitStepStatus status = VisitStepStatus.pending,
    }) => VisitStep(
      id: kind.name,
      lineId: lineId,
      kind: kind,
      actor: VisitStepActor.professional,
      status: status,
    );
    VisitFlow flow(VisitStepStatus? authorization) => VisitFlow(
      steps: [
        if (authorization != null)
          step(VisitStepKind.photoAuthorization, status: authorization),
        step(VisitStepKind.photosBefore, lineId: 'laser'),
      ],
      consentSigned: const {},
    );

    test('no se hacen mientras la clienta no responda a su autorización', () {
      final waiting = flow(VisitStepStatus.pending);
      expect(waiting.photosAwaitAnswer, isTrue);
      expect(waiting.photosPending('laser', PhotoMoment.before), isTrue);
      expect(waiting.photosDue('laser', PhotoMoment.before), isFalse);
    });

    test(
      'se hacen cuando ha respondido, o si el centro omitió preguntarle',
      () {
        for (final answered in [
          VisitStepStatus.done,
          VisitStepStatus.skipped,
        ]) {
          expect(flow(answered).photosDue('laser', PhotoMoment.before), isTrue);
        }
      },
    );

    test('se hacen si ya las tenía autorizadas de otra visita', () {
      final known = flow(null);
      expect(known.photosAwaitAnswer, isFalse);
      expect(known.photosDue('laser', PhotoMoment.before), isTrue);
      expect(known.photosDue('laser', PhotoMoment.after), isFalse);
    });
  });
}
