import 'agenda_viewer.dart';
import 'appointment_service.dart';
import 'appointment_status.dart';
import 'minute_span.dart';

/// Una cita del día, entera: de quién es, sus servicios, su importe y en qué punto está.
///
/// Qué se puede hacer con ella en cada estado lo decide el servidor; aquí se repite solo
/// para no ofrecer en pantalla lo que va a rechazar.
class AgendaAppointment {
  const AgendaAppointment({
    required this.id,
    required this.visit,
    required this.payment,
    required this.span,
    required this.currency,
    required this.total,
    required this.deposit,
    required this.services,
    this.clientId,
    this.clientName,
    this.clientPhone,
    this.clientTags = const [],
    this.notes,
    this.depositDue,
    this.walkIn = false,
  });

  final String id;

  /// Es una atención sin cita: nació con la clienta ya en el centro.
  final bool walkIn;

  /// `null` si es una clienta de paso: no tiene ficha.
  final String? clientId;

  /// `null` si es una clienta de paso o si su ficha se suprimió.
  final String? clientName;
  final String? clientPhone;

  /// Las etiquetas de la clienta («VIP», «Sensible al dolor»), por nombre: cómo se llama cada una y su
  /// color, opaco, como `0xFFRRGGBB`, o `null` si no tiene.
  final List<({String name, int? color})> clientTags;

  final VisitStatus visit;
  final PaymentStatus payment;

  /// Desde que empieza su primer servicio hasta que acaba el último.
  final MinuteSpan span;

  final String currency;
  final double total;

  /// Adelanto exigido; cero si no pide.
  final double deposit;

  /// Hasta cuándo se le guarda el hueco a la espera del adelanto, en el reloj de la sede;
  /// `null` si no espera ninguno.
  final DateTime? depositDue;

  /// Sus servicios, por hora de inicio. Incluye los que no ocupan agenda.
  final List<AppointmentService> services;
  final String? notes;

  /// La misma cita con la visita y los servicios en otro punto.
  AgendaAppointment advanced({
    required VisitStatus visit,
    required List<AppointmentService> services,
  }) => AgendaAppointment(
    id: id,
    clientId: clientId,
    clientName: clientName,
    clientPhone: clientPhone,
    clientTags: clientTags,
    visit: visit,
    payment: payment,
    span: span,
    currency: currency,
    total: total,
    deposit: deposit,
    depositDue: depositDue,
    services: services,
    notes: notes,
    walkIn: walkIn,
  );

  /// Está a la espera de que se cobre su adelanto en caja.
  bool get awaitsDeposit => visit == VisitStatus.pendingDeposit;

  /// La clienta puede confirmar que viene: solo una cita reservada y sin confirmar.
  bool get canConfirm => visit == VisitStatus.booked;

  /// Se puede quitar la confirmación, si se dio por error.
  bool get canUnconfirm => visit == VisitStatus.confirmed;

  /// Se puede marcar que ha llegado, o que no se ha presentado.
  bool get canArrive =>
      visit == VisitStatus.booked || visit == VisitStatus.confirmed;

  /// Solo se cancela lo que aún no ha empezado: una clienta que ya llegó no «cancela».
  bool get canCancel => awaitsDeposit || canArrive;

  /// Una atención sin cita en la que aún no se ha hecho nada se cancela: se registró por
  /// error, o la clienta se fue antes de empezar. No cuenta como falta.
  bool get canCancelWalkIn =>
      walkIn && visit == VisitStatus.arrived && _nothingDone;

  /// Se marcó como llegada por error y aún no se ha hecho nada: vuelve a como estaba.
  bool get canUndoArrival =>
      !walkIn && visit == VisitStatus.arrived && _nothingDone;

  /// Ningún servicio empezado ni resuelto, y nada cobrado.
  bool get _nothingDone =>
      payment != PaymentStatus.paid &&
      services.every((service) => service.status == LineStatus.pending);

  /// Se puede llevar a otra hora mientras no haya empezado ninguno de sus servicios,
  /// aunque la clienta ya esté en el centro.
  bool get canMove =>
      (canCancel || visit == VisitStatus.arrived) &&
      services.every((service) => service.status == LineStatus.pending);

  /// La clienta está en el centro: sus servicios se pueden iniciar y finalizar.
  bool get attending =>
      visit == VisitStatus.arrived || visit == VisitStatus.inProgress;

  /// Se le puede cobrar: desde que la clienta llega, y mientras no esté pagada. Si no se
  /// hizo ninguno de sus servicios, no hay nada que cobrar (la caja tampoco la muestra).
  bool get canCharge =>
      total > 0 &&
      payment != PaymentStatus.paid &&
      (attending || visit == VisitStatus.completed);

  /// Ya ha terminado y aún no ha pagado lo que se le hizo: se va sin pagar si nadie lo ve.
  bool get toCharge =>
      visit == VisitStatus.completed &&
      canCharge &&
      services.any((service) => service.status == LineStatus.completed);

  /// Lo que le queda por pagar: el adelanto que ya pagó se le descuenta.
  double get due =>
      payment == PaymentStatus.depositPaid ? total - deposit : total;

  /// El servicio que toca, de los que [viewer] puede llevar: el que está en curso o, si no
  /// hay ninguno, el primero pendiente. `null` si no le toca nada.
  AppointmentService? nextService(AgendaViewer viewer) {
    if (!attending) {
      return null;
    }
    final mine = services.where(
      (service) => !service.resolved && viewer.mayAdvance(service),
    );
    for (final service in mine) {
      if (service.status == LineStatus.inProgress) {
        return service;
      }
    }
    return mine.firstOrNull;
  }
}
