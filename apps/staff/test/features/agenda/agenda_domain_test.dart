import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_column.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_day.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry_state.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_service.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/day_opening.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:embed_staff/features/agenda/domain/model/photo_moment.dart';
import 'package:embed_staff/features/agenda/domain/model/professional.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_action.dart';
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
    AppointmentService service(String id, LineStatus status) =>
        AppointmentService(
          lineId: id,
          serviceId: 'corte',
          serviceName: 'Corte',
          professionalId: 'carla',
          professionalName: 'Carla Rojas',
          startMinute: 10 * 60,
          price: 65,
          status: status,
          requiresConsent: false,
        );

    AgendaAppointment at(
      VisitStatus visit, {
      PaymentStatus payment = PaymentStatus.unpaid,
      List<LineStatus> lines = const [LineStatus.pending],
    }) => AgendaAppointment(
      id: 'c',
      visit: visit,
      payment: payment,
      span: const MinuteSpan(10 * 60, 11 * 60),
      currency: 'PEN',
      total: 65,
      deposit: 0,
      // La cita es el 19 a las 10:00, y el centro pide 24 horas.
      lateCancelFrom: DateTime(2026, 11, 18, 10),
      lateNoticeHours: 24,
      services: [
        for (final (index, status) in lines.indexed) service('l$index', status),
      ],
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

    test('antes de llegar la cancela la clienta, o el centro', () {
      for (final visit in [
        VisitStatus.pendingDeposit,
        VisitStatus.booked,
        VisitStatus.confirmed,
      ]) {
        expect(at(visit).cancelChoices, [
          VisitAction.cancelByClient,
          VisitAction.cancelByCenter,
        ]);
      }
    });

    test('ya en el centro, se va sin hacerse nada o se registró por error', () {
      expect(at(VisitStatus.arrived).cancelChoices, [
        VisitAction.leaveUnserved,
        VisitAction.cancelByCenter,
      ]);
      // Cobrada, o con un servicio ya dejado sin hacer, no es un error: algo pasó.
      expect(
        at(VisitStatus.arrived, payment: PaymentStatus.paid).cancelChoices,
        [VisitAction.leaveUnserved],
      );
      expect(
        at(
          VisitStatus.arrived,
          lines: [LineStatus.notPerformed, LineStatus.pending],
        ).cancelChoices,
        [VisitAction.leaveUnserved],
      );
    });

    test('con algún servicio empezado o hecho, la visita ya no se cancela', () {
      expect(
        at(VisitStatus.inProgress, lines: [LineStatus.inProgress]).canCancel,
        isFalse,
      );
      expect(
        at(
          VisitStatus.inProgress,
          lines: [LineStatus.completed, LineStatus.pending],
        ).canCancel,
        isFalse,
      );
      expect(
        at(VisitStatus.completed, lines: [LineStatus.completed]).canCancel,
        isFalse,
      );
    });

    test('cancelar cuenta como falta desde que falta menos de lo que pide el '
        'centro', () {
      final booked = at(VisitStatus.booked);
      expect(booked.cancelsLate(DateTime(2026, 11, 18, 9, 59)), isFalse);
      expect(booked.cancelsLate(DateTime(2026, 11, 18, 10)), isFalse);
      expect(booked.cancelsLate(DateTime(2026, 11, 18, 10, 1)), isTrue);
    });

    test('dejar sin hacer lo único que queda es dejar sin hacer la visita', () {
      final single = at(VisitStatus.arrived);
      expect(single.endsUnservedWithout(single.services.single), isTrue);
      expect(single.isWholeVisit(single.services.single), isTrue);

      // Con otro servicio por hacer, la visita sigue.
      final two = at(
        VisitStatus.arrived,
        lines: [LineStatus.pending, LineStatus.pending],
      );
      expect(two.endsUnservedWithout(two.services.first), isFalse);
      expect(two.isWholeVisit(two.services.first), isFalse);

      // Si el otro se hizo, lo que se hizo se queda: la visita acaba atendida.
      final oneDone = at(
        VisitStatus.inProgress,
        lines: [LineStatus.completed, LineStatus.pending],
      );
      expect(oneDone.endsUnservedWithout(oneDone.services.last), isFalse);

      // Empezado y parado: acaba sin hacerse nada, pero no es «cancelar».
      final started = at(
        VisitStatus.inProgress,
        lines: [LineStatus.inProgress],
      );
      expect(started.endsUnservedWithout(started.services.single), isTrue);
      expect(started.isWholeVisit(started.services.single), isFalse);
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
