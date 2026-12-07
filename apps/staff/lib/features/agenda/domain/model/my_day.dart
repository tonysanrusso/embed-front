import 'agenda_appointment.dart';
import 'agenda_day.dart';
import 'agenda_viewer.dart';
import 'appointment_service.dart';
import 'appointment_status.dart';
import 'photo_moment.dart';
import 'visit_flow.dart';

/// En qué punto está un servicio para la profesional que lo realiza.
enum MyServiceMoment {
  /// La clienta aún no ha llegado.
  expected,

  /// Ha llegado, pero le queda algo por hacer antes de pasar a cabina.
  inReception,

  /// Ha llegado y no le falta nada: puede pasar.
  ready,

  /// El servicio está en marcha.
  inProgress,

  /// Finalizado, y la clienta aún no ha pagado: solo lo ve así quien puede cobrárselo.
  toCharge,

  /// Finalizado, con sus notas o sus fotos de después por dejar hechas.
  toWrite,

  /// Finalizado y sin nada pendiente.
  done,

  /// No se realizó.
  dropped,
}

/// En qué va con retraso un servicio.
enum MyDelayKind {
  /// Ya era su hora y la clienta no ha llegado.
  late,

  /// Sigue en curso pasada la hora a la que tenía que acabar.
  overrun,
}

/// Un servicio del día de una profesional, con la cita a la que pertenece.
class MyService {
  const MyService({
    required this.appointment,
    required this.service,
    required this.moment,
    required this.owesWriting,
    required this.notesPending,
    this.endMinute,
  });

  /// Los minutos de margen antes de decir que algo va con retraso: menos es ruido.
  static const graceMinutes = 10;

  final AgendaAppointment appointment;
  final AppointmentService service;
  final MyServiceMoment moment;

  /// A qué hora tenía que acabar, en minutos desde la medianoche de la sede; `null` si
  /// no ocupa agenda.
  final int? endMinute;

  /// Si a esa hora va con retraso, en qué y cuántos minutos: la clienta que no llega, o
  /// el servicio que se alarga y va a pisar al siguiente. `null` si va en hora, o dentro
  /// del margen.
  ({MyDelayKind kind, int minutes})? delayAt(int nowMinute) {
    final end = endMinute;
    if (moment == MyServiceMoment.expected &&
        nowMinute - service.startMinute >= graceMinutes) {
      return (kind: MyDelayKind.late, minutes: nowMinute - service.startMinute);
    }
    if (moment == MyServiceMoment.inProgress &&
        end != null &&
        nowMinute - end >= graceMinutes) {
      return (kind: MyDelayKind.overrun, minutes: nowMinute - end);
    }
    return null;
  }

  /// Finalizado, con sus notas o sus fotos de después por dejar hechas. Puede estar además
  /// por cobrar: lo uno no quita lo otro.
  final bool owesWriting;

  /// Lo que falta por escribir son las notas; si no, son solo las fotos de después.
  final bool notesPending;
}

/// El día de una profesional: sus servicios por hora, cuál le toca ahora y qué dejó por
/// escribir.
class MyDay {
  const MyDay(this.services);

  /// Compone el día de [viewer] con las citas del día y los pasos de las suyas.
  ///
  /// [flows] trae los pasos por cita; una cita sin pasos (la clienta no ha llegado, o no
  /// los lleva) no está.
  factory MyDay.of({
    required AgendaDay day,
    required Map<String, VisitFlow> flows,
    required AgendaViewer viewer,
  }) {
    // Hasta cuándo ocupa cada servicio su hueco, tal como lo pinta la agenda.
    final ends = {
      for (final column in day.columns)
        for (final entry in column.entries) entry.lineId: entry.span.end,
    };
    final services = [
      for (final appointment in day.appointments)
        for (final service in appointment.services)
          if (service.professionalId == viewer.employeeId)
            _service(
              appointment,
              service,
              flows[appointment.id],
              viewer,
              ends[service.lineId],
            ),
    ]..sort((a, b) => a.service.startMinute.compareTo(b.service.startMinute));
    return MyDay(services);
  }

  /// Sus servicios del día, por hora de inicio.
  final List<MyService> services;

  /// El que le toca ahora: el que tiene en marcha o, si no, la primera clienta que puede
  /// pasar. `null` si no hay ninguno de los dos.
  MyService? get now =>
      _first(MyServiceMoment.inProgress) ?? _first(MyServiceMoment.ready);

  /// Lo siguiente, cuando ahora no le toca nada: quien ya espera en recepción o, si no
  /// hay nadie, la primera que falta por llegar. `null` si le toca algo o no queda nada.
  MyService? get next => now != null
      ? null
      : _first(MyServiceMoment.inReception) ?? _first(MyServiceMoment.expected);

  /// Cuántos de sus servicios de hoy ha hecho ya, le falte o no algo por escribir o por
  /// cobrar.
  int get performed => services
      .where((service) => service.service.status == LineStatus.completed)
      .length;

  /// Lo que dejó para después al finalizar.
  List<MyService> get toWrite =>
      services.where((service) => service.owesWriting).toList();

  MyService? _first(MyServiceMoment moment) =>
      services.where((service) => service.moment == moment).firstOrNull;

  static MyService _service(
    AgendaAppointment appointment,
    AppointmentService service,
    VisitFlow? flow,
    AgendaViewer viewer,
    int? endMinute,
  ) {
    final notes = flow != null && flow.notesPending(service.lineId);
    // Las notas y las fotos las deja hechas quien puede escribir en la ficha.
    final owes =
        viewer.clinicalPermission &&
        flow != null &&
        (notes || flow.photosDue(service.lineId, PhotoMoment.after));
    final moment = switch (service.status) {
      LineStatus.notPerformed => MyServiceMoment.dropped,
      // Que se vaya sin pagar corre más prisa que lo que queda por escribir.
      LineStatus.completed
          when appointment.toCharge && viewer.mayCharge(appointment) =>
        MyServiceMoment.toCharge,
      LineStatus.completed =>
        owes ? MyServiceMoment.toWrite : MyServiceMoment.done,
      LineStatus.inProgress => MyServiceMoment.inProgress,
      LineStatus.pending when !appointment.attending =>
        MyServiceMoment.expected,
      LineStatus.pending =>
        flow != null && flow.holdsBack(service.lineId)
            ? MyServiceMoment.inReception
            : MyServiceMoment.ready,
    };
    return MyService(
      appointment: appointment,
      service: service,
      moment: moment,
      owesWriting: service.status == LineStatus.completed && owes,
      notesPending: notes,
      endMinute: endMinute,
    );
  }
}
