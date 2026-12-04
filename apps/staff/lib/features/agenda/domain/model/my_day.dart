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

  /// Finalizado, con sus notas o sus fotos de después por dejar hechas.
  toWrite,

  /// Finalizado y sin nada pendiente.
  done,

  /// No se realizó.
  dropped,
}

/// Un servicio del día de una profesional, con la cita a la que pertenece.
class MyService {
  const MyService({
    required this.appointment,
    required this.service,
    required this.moment,
    required this.notesPending,
  });

  final AgendaAppointment appointment;
  final AppointmentService service;
  final MyServiceMoment moment;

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
    final services = [
      for (final appointment in day.appointments)
        for (final service in appointment.services)
          if (service.professionalId == viewer.employeeId)
            _service(appointment, service, flows[appointment.id], viewer),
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

  /// Cuántos de sus servicios de hoy ha hecho ya, le falte o no algo por escribir.
  int get performed => services
      .where(
        (service) =>
            service.moment == MyServiceMoment.done ||
            service.moment == MyServiceMoment.toWrite,
      )
      .length;

  /// Lo que dejó para después al finalizar.
  List<MyService> get toWrite => services
      .where((service) => service.moment == MyServiceMoment.toWrite)
      .toList();

  MyService? _first(MyServiceMoment moment) =>
      services.where((service) => service.moment == moment).firstOrNull;

  static MyService _service(
    AgendaAppointment appointment,
    AppointmentService service,
    VisitFlow? flow,
    AgendaViewer viewer,
  ) {
    final notes = flow != null && flow.notesPending(service.lineId);
    // Las notas y las fotos las deja hechas quien puede escribir en la ficha.
    final owes =
        viewer.clinicalPermission &&
        flow != null &&
        (notes || flow.photosDue(service.lineId, PhotoMoment.after));
    final moment = switch (service.status) {
      LineStatus.notPerformed => MyServiceMoment.dropped,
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
      notesPending: notes,
    );
  }
}
