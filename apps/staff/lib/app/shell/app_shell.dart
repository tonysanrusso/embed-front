import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/device/screen_off.dart';
import '../../core/links/link_opener.dart';
import '../../core/ui/client_words.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../core/ui/widgets/initials_avatar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../features/access/application/session_controller.dart';
import '../../features/access/domain/model/employee_role.dart';
import '../../features/access/domain/model/own_center.dart';
import '../../features/access/domain/model/session_employee.dart';
import '../../features/access/presentation/session_home_screen.dart';
import '../../features/agenda/application/agenda_controller.dart';
import '../../features/agenda/application/agenda_ports.dart';
import '../../features/agenda/domain/model/agenda_failure.dart';
import '../../features/agenda/domain/model/agenda_appointment.dart';
import '../../features/agenda/domain/model/agenda_viewer.dart';
import '../../features/agenda/domain/model/appointment_service.dart';
import '../../features/agenda/domain/model/appointment_status.dart';
import '../../features/agenda/domain/model/visit_outcome.dart';
import '../../features/agenda/presentation/agenda_screen.dart';
import '../../features/agenda/presentation/finish_service_flow.dart';
import '../../features/agenda/presentation/my_day_screen.dart';
import '../../features/agenda/presentation/session_photos_flow.dart';
import '../../features/agenda/presentation/session_task.dart';
import '../../features/booking/domain/model/appointment_to_move.dart';
import '../../features/booking/domain/model/client_summary.dart';
import '../../features/cash/application/cash_desk.dart';
import '../../features/cash/application/cash_ports.dart';
import '../../features/cash/domain/model/appointment_ending.dart';
import '../../features/cash/domain/model/sale_origin.dart';
import '../../features/cash/presentation/cash_screen.dart';
import '../../features/cash/presentation/widgets/cash_glance.dart';
import '../../features/cash/presentation/deposit_outcome_flow.dart';
import '../../features/cash/presentation/widgets/sale_flow.dart';
import '../../features/booking/domain/model/move_line.dart';
import '../../features/booking/presentation/move_appointment_flow.dart';
import '../../features/booking/domain/model/waitlist_entry.dart';
import '../../features/booking/presentation/new_appointment_flow.dart';
import '../../core/ui/clock_text.dart';
import '../../features/booking/application/booking_ports.dart';
import '../../features/booking/domain/model/booking_failure.dart';
import '../../features/booking/domain/model/freed_slot.dart';
import '../../features/booking/presentation/waitlist_screen.dart';
import '../../features/booking/presentation/widgets/freed_slot_banner.dart';
import '../../features/client_mode/presentation/client_mode_flow.dart';
import '../../features/clients/application/clients_ports.dart';
import '../../features/clients/domain/model/client_profile.dart';
import '../../features/clients/domain/model/clients_viewer.dart';
import '../../features/clients/presentation/client_data_flow.dart';
import '../../features/clients/presentation/clients_screen.dart';
import '../../features/reminders/application/reminders_ports.dart';
import '../../features/reminders/presentation/reminders_screen.dart';
import '../../features/settings/domain/model/screen_lock.dart';
import '../../features/settings/domain/model/settings_failure.dart';
import '../../features/settings/application/settings_ports.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/widgets/own_schedule.dart';
import '../../l10n/app_localizations.dart';
import 'app_section.dart';
import 'inactivity_watcher.dart';

/// Marco de la app con la sesión abierta: barra lateral con las secciones, aviso de centro
/// suspendido y bloqueo por inactividad.
///
/// Es el único sitio que conoce a la vez todas las funcionalidades: cada una ignora a las
/// demás.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    required this.employee,
    required this.center,
    required this.locked,
    super.key,
  });

  final SessionEmployee employee;
  final OwnCenter center;

  /// La sesión está bloqueada y la pantalla de PIN la tapa.
  final bool locked;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late AppSection _section = _start();

  /// Quien tiene la sesión ya ha ido por su cuenta a una sección: desde ahí no se la
  /// lleva a otra.
  bool _chose = false;

  /// Por dónde empieza quien tiene la sesión, con lo que ya se sabe del equipo. Si aún
  /// no se ha preguntado cuántas atienden, [_settleStart] lo corrige al saberlo.
  AppSection _start() => AppSection.startOf(
    _roles,
    // Solo se pregunta por el equipo si de ello depende su inicio.
    attendsAlone:
        AppSection.startDependsOnTeam(_roles) &&
        ref.read(attendingCountProvider).value == 1,
  );

  /// La cita que se está reservando: el día para el que se abre y el de hoy en la sede.
  /// `null` si no hay ninguna en marcha.
  /// [waiting]: la cita es para alguien de la lista de espera. [client]: para quién es, si
  /// ya se sabe. [wanted]: se abre desde un rato libre de la agenda, con esa profesional
  /// y esa hora.
  ({
    DateTime day,
    DateTime today,
    WaitlistEntry? waiting,
    ClientSummary? client,
    bool walkIn,
    ({String professionalId, int minute})? wanted,
  })?
  _booking;

  /// La lista de espera está abierta.
  bool _waitlistOpen = false;

  /// Cuántas veces se ha ido, desde una ficha, a la copia de los datos de Ajustes.
  int _dataExportsVisits = 0;

  /// Las veces que se ha llevado a quien administra a la puesta en marcha.
  int _setupVisits = 0;

  /// Las veces que se ha ido, desde «Mi día», a ver el propio horario.
  int _accountVisits = 0;

  @override
  void initState() {
    super.initState();
    _settleStart();
  }

  /// Decide lo que del inicio no se sabe sin preguntar al servidor.
  ///
  /// Quien administra un centro que aún no puede dar citas empieza por la puesta en
  /// marcha: es lo único que tiene sentido hacer, y la agenda está vacía. Y quien atiende
  /// y además lleva el mostrador empieza por su día si es la única que atiende. Si algo
  /// no se puede saber, empieza por donde siempre.
  Future<void> _settleStart() async {
    if (_admin) {
      try {
        final progress = await ref.read(setupProgressProvider.future);
        if (mounted && !progress.readyToBook) {
          setState(() {
            _setupVisits++;
            _section = AppSection.settings;
          });
          return;
        }
      } on SettingsFailure {
        // Se sigue con lo demás.
      }
    }
    if (!mounted || !AppSection.startDependsOnTeam(_roles)) {
      return;
    }
    try {
      final attending = await ref.read(attendingCountProvider.future);
      // Solo si no se ha movido ya por su cuenta.
      if (mounted && !_chose && attending == 1) {
        setState(() => _section = AppSection.myDay);
      }
    } on AgendaFailure {
      // La próxima vez se vuelve a preguntar.
      ref.invalidate(attendingCountProvider);
    }
  }

  /// Un hueco que se acaba de liberar y en el que encaja alguien de la lista de espera:
  /// qué día es, cuándo se dice que es y quiénes encajan.
  ({DateTime day, FittingSlot slot})? _freed;

  /// La lista de espera se ha abierto para ver quién encaja en ese hueco.
  ({DateTime day, FittingSlot slot})? _seeingFreed;

  /// La cita que se está cambiando, con el día de hoy en la sede; `null` si no hay
  /// ninguna. [canNotify] dice si tiene a quién avisar por WhatsApp: una clienta con
  /// ficha, que es quien tiene teléfono.
  ({AppointmentToMove appointment, DateTime today, bool canNotify})? _moving;

  /// La cita cuya clienta tiene la tablet en la mano, y su ficha; `null` si no la tiene
  /// nadie.
  ({String appointmentId, String clientId})? _clientMode;

  /// La cita a cuya clienta se le están completando los datos, y su ficha; `null` si a
  /// ninguna.
  /// [markStep]: es una cita que ya ha llegado, y con la ficha completa su paso queda
  /// hecho. Si se completa antes de que llegue, solo se guarda la ficha.
  ({String appointmentId, String clientId, bool markStep})? _completing;

  /// La cita que se está cobrando desde su detalle, y de quién es.
  ({SaleOrigin origin, String about})? _charging;

  /// La cita, que ya no se va a hacer, de cuyo adelanto se está viendo qué pasa: de quién
  /// era y por qué no se hace.
  ({String appointmentId, String about, AppointmentEnding ending})? _depositOf;

  /// Lo que se está haciendo con la sesión de un servicio a pantalla completa (sus fotos
  /// de antes o su cierre); `null` si nada.
  ({
    SessionTask task,
    String appointmentId,
    AppointmentService service,
    String about,
  })?
  _session;

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Al volver de un bloqueo se enseña la agenda como está ahora, sin esperar a su
    // siguiente consulta: mientras tanto la clienta ha podido firmar en esta misma tablet.
    if (oldWidget.locked && !widget.locked) {
      // Fuera de la construcción de la pantalla, que es cuando llega este aviso.
      Future.microtask(() {
        if (mounted) {
          ref.read(agendaControllerProvider.notifier).reload();
        }
      });
    }
  }

  /// Administradoras y recepción: llevan la agenda y dan de alta clientas.
  bool get _frontDesk =>
      widget.employee.roles.contains(EmployeeRole.admin) ||
      widget.employee.roles.contains(EmployeeRole.reception);

  Set<EmployeeRole> get _roles => widget.employee.roles;

  /// Anular una venta es cosa de una administradora.
  bool get _admin => _roles.contains(EmployeeRole.admin);

  /// Reservar y mover citas es cosa suya y de la profesional con permiso expreso de agenda.
  bool get _canBook => _frontDesk || widget.employee.schedulingPermission;

  /// Cobrar es cosa suya y de quien atiende con el permiso expreso de cobrar, que solo
  /// cobra las citas en las que atiende: eso lo decide cada pantalla con `AgendaViewer`.
  bool get _canCharge => _frontDesk || widget.employee.chargingPermission;

  void _startBooking() {
    final agenda = ref.read(agendaControllerProvider);
    final day = agenda.day;
    final today = agenda.today;
    if (day != null && today != null) {
      setState(() {
        _booking = (
          day: day,
          today: today,
          waiting: null,
          client: null,
          walkIn: false,
          wanted: null,
        );
      });
    }
  }

  /// Desde «Mi día»: «Nueva cita» empezando por hoy, se esté viendo el día que se esté
  /// viendo en la agenda.
  void _startBookingToday() {
    final today = ref.read(agendaControllerProvider).today;
    if (today != null) {
      setState(() {
        _booking = (
          day: today,
          today: today,
          waiting: null,
          client: null,
          walkIn: false,
          wanted: null,
        );
      });
    }
  }

  /// Desde un rato libre de la agenda: «Nueva cita» para ese día, con esa profesional y
  /// esa hora ya puestas. En un día que ya pasó no hay nada que reservar ahí: se abre la
  /// de siempre.
  void _startBookingAt(String professionalId, int minute) {
    final agenda = ref.read(agendaControllerProvider);
    final day = agenda.day;
    final today = agenda.today;
    if (day != null && today != null) {
      setState(() {
        _booking = (
          day: day,
          today: today,
          waiting: null,
          client: null,
          walkIn: false,
          wanted: day.isBefore(today)
              ? null
              : (professionalId: professionalId, minute: minute),
        );
      });
    }
  }

  /// «Atender ahora»: alguien que ha llegado sin cita. Siempre es para hoy.
  void _startAttending() {
    final today = ref.read(agendaControllerProvider).today;
    if (today != null) {
      setState(() {
        _booking = (
          day: today,
          today: today,
          waiting: null,
          client: null,
          walkIn: true,
          wanted: null,
        );
      });
    }
  }

  /// Desde la lista de espera: abre la reserva para esa clienta. Si se está mirando quién
  /// encaja en un hueco liberado, en el día de ese hueco; si no, en el primer día que le
  /// vale y que no ha pasado.
  void _bookFromWaitlist(WaitlistEntry entry) {
    final today = ref.read(agendaControllerProvider).today;
    if (today != null) {
      final wanted = _seeingFreed?.day ?? entry.from;
      setState(() {
        _booking = (
          day: wanted.isBefore(today) ? today : wanted,
          today: today,
          waiting: entry,
          client: entry.client,
          walkIn: false,
          wanted: null,
        );
      });
    }
  }

  /// Desde la ficha de una clienta: «Nueva cita» para ella, desde hoy. La ficha sigue
  /// debajo, y al reservar enseña la cita nueva.
  void _bookFor(ClientProfile profile) {
    final today = ref.read(agendaControllerProvider).today;
    if (today != null) {
      setState(() {
        _booking = (
          day: today,
          today: today,
          waiting: null,
          client: ClientSummary(
            id: profile.id,
            fullName: profile.fullName,
            phone: profile.phone,
            fullRegistration: profile.fullRegistration,
            documentNumber: profile.documentNumber,
            tags: [
              for (final tag in profile.tags)
                (name: tag.name, color: tag.color),
            ],
          ),
          walkIn: false,
          wanted: null,
        );
      });
    }
  }

  /// Una cita cancelada o movida ha dejado un hueco: si sigue por delante y alguien de la
  /// lista de espera encaja en él, se avisa. Solo a recepción, que es quien lleva la
  /// lista. Que no se pueda mirar no es un fallo que enseñar: es una ayuda.
  Future<void> _slotFreed(FreedSlot freed) async {
    final agenda = ref.read(agendaControllerProvider);
    final today = agenda.today;
    final nowMinute = agenda.nowMinute;
    if (!_frontDesk ||
        today == null ||
        nowMinute == null ||
        !freed.isAhead(today: today, nowMinute: nowMinute)) {
      return;
    }
    final locale = Localizations.localeOf(context).toLanguageTag();
    final l10n = AppLocalizations.of(context);
    final Set<String> ids;
    try {
      ids = await ref
          .read(bookingGatewayProvider)
          .waitlistFitting(
            day: freed.day,
            professionalByService: freed.professionalByService,
          );
    } on BookingFailure {
      return;
    }
    if (!mounted || ids.isEmpty) {
      return;
    }
    setState(() {
      _freed = (
        day: freed.day,
        slot: (
          when: l10n.waitlistFreedWhen(
            DateFormat.MMMEd(locale).format(freed.day),
            clockText(freed.startMinute),
          ),
          ids: ids,
        ),
      );
    });
  }

  /// [walkIn]: lo reservado es una atención sin cita.
  void _closeBooking({required bool booked, bool walkIn = false}) {
    // Reservada desde la lista de espera, ya no hace falta la lista delante.
    final fromWaitlist = _booking?.waiting != null;
    setState(() {
      _booking = null;
      if (booked && fromWaitlist) {
        _waitlistOpen = false;
        _seeingFreed = null;
      }
    });
    if (booked) {
      // Si se reservó desde una ficha, sus citas ya no son las que tenía.
      ref.invalidate(clientVisitsProvider);
      final l10n = AppLocalizations.of(context);
      _agendaChanged(walkIn ? l10n.walkInDone : l10n.bookingDone);
    }
  }

  /// No cabía ese día y la clienta ha quedado en la lista de espera.
  void _waitlisted() {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _booking = null);
    messenger.showSnackBar(SnackBar(content: Text(l10n.waitlistAdded)));
  }

  /// Abre «Mover la cita» con lo que la agenda sabe de ella. La reserva no conoce a la
  /// agenda: aquí se le pasa la cita en sus propios términos.
  void _startMoving(AgendaAppointment appointment, DateTime day) {
    final today = ref.read(agendaControllerProvider).today;
    if (today == null) {
      return;
    }
    setState(() {
      _moving = (
        today: today,
        canNotify: appointment.clientPhone != null,
        appointment: AppointmentToMove(
          appointmentId: appointment.id,
          clientName: appointment.clientName,
          day: day,
          startMinute: appointment.span.start,
          endMinute: appointment.span.end,
          notes: appointment.notes,
          lines: [
            for (final service in appointment.services)
              MoveLine(
                lineId: service.lineId,
                serviceId: service.serviceId,
                variantId: service.variantId,
                serviceName: service.serviceName,
                professionalId: service.professionalId,
                professionalName: service.professionalName,
              ),
          ],
        ),
      );
    });
  }

  /// La cita ya está en su nueva hora. La que tenía queda libre, salvo que la nueva la
  /// pise: moverla media hora no deja hueco para nadie.
  void _moved(DateTime day, int startMinute) {
    final moving = _moving;
    final left = moving?.appointment;
    setState(() => _moving = null);
    // Si ha cambiado de día o de hora y tiene teléfono, se ofrece avisarla: quien la
    // cambió hablando con ella no lo necesita, y por eso no se impone.
    final rescheduled =
        left != null && (left.day != day || left.startMinute != startMinute);
    _agendaChanged(
      AppLocalizations.of(context).moveDone,
      action: left != null && rescheduled && (moving?.canNotify ?? false)
          ? SnackBarAction(
              label: AppLocalizations.of(context).moveNotify,
              onPressed: () => _notifyMoved(left.appointmentId),
            )
          : null,
    );
    if (left == null) {
      return;
    }
    final freed = FreedSlot(
      day: left.day,
      startMinute: left.startMinute,
      endMinute: left.endMinute,
      professionalByService: {
        for (final line in left.lines) line.serviceId: line.professionalId,
      },
    );
    if (!freed.stillTakenAt(day: day, startMinute: startMinute)) {
      _slotFreed(freed);
    }
  }

  /// Pasa la tablet a la clienta de una cita. Una clienta de paso no tiene nada que hacer
  /// en ella.
  void _handOver(AgendaAppointment appointment) {
    final clientId = appointment.clientId;
    if (clientId != null) {
      setState(() {
        _clientMode = (appointmentId: appointment.id, clientId: clientId);
      });
    }
  }

  /// Sale del modo clienta. La tablet queda bloqueada siempre: quien la recoja entra con
  /// su PIN y, al entrar, la agenda se pone al día.
  void _closeClientMode() {
    setState(() => _clientMode = null);
    ref.read(sessionControllerProvider.notifier).lock();
  }

  /// Abre los datos de la clienta de una cita para completar los que sus servicios exigen.
  void _completeData(AgendaAppointment appointment) {
    final clientId = appointment.clientId;
    if (clientId != null) {
      setState(() {
        _completing = (
          appointmentId: appointment.id,
          clientId: clientId,
          markStep: true,
        );
      });
    }
  }

  /// Una cita con el adelanto pagado ya no se va a hacer: se ve qué pasa con él.
  void _depositLeft(AgendaAppointment appointment, VisitOutcome outcome) {
    setState(() {
      _depositOf = (
        appointmentId: appointment.id,
        about:
            appointment.clientName ??
            AppLocalizations.of(context)
                .agendaWalkIn(ClientWords.of(context).singularTitle),
        ending: switch (outcome) {
          VisitOutcome.cancelledByCenter => AppointmentEnding.cancelledByCenter,
          VisitOutcome.noShow => AppointmentEnding.noShow,
          VisitOutcome.notPerformed => AppointmentEnding.notPerformed,
          // Aquí solo llega una cita que ya no está en pie.
          VisitOutcome.cancelledOnTime ||
          VisitOutcome.cancelledLate ||
          VisitOutcome.done => AppointmentEnding.cancelledByClient,
        },
      );
    });
  }

  /// Una cita de ese día ya no se va a hacer: su hueco puede servirle a quien espera uno.
  void _appointmentLeft(AgendaAppointment appointment, DateTime day) =>
      _slotFreed(
        FreedSlot(
          day: day,
          startMinute: appointment.span.start,
          endMinute: appointment.span.end,
          professionalByService: {
            for (final service in appointment.services)
              service.serviceId: service.professionalId,
          },
        ),
      );

  /// Abre el cobro de una cita, o el de su adelanto si aún lo espera, sin salir de donde
  /// se estaba.
  void _charge(AgendaAppointment appointment) {
    setState(() {
      _charging = (
        origin: appointment.awaitsDeposit
            ? SaleOrigin.deposit(appointment.id)
            : SaleOrigin.appointment(appointment.id),
        about:
            appointment.clientName ??
            AppLocalizations.of(context)
                .agendaWalkIn(ClientWords.of(context).singularTitle),
      );
    });
  }

  /// El cobro se cierra, se haya cobrado o no: la agenda, la caja y lo que queda por
  /// preparar del día se ponen al día.
  void _closeCharge() {
    setState(() => _charging = null);
    ref.read(agendaControllerProvider.notifier).reload();
    ref.read(cashDeskProvider).refresh();
    ref.invalidate(dayRemindersProvider);
  }

  /// Desde «Preparar el día», antes de que la clienta llegue: abre sus datos para
  /// completarlos.
  void _completeAhead(String appointmentId, String clientId) {
    setState(() {
      _completing = (
        appointmentId: appointmentId,
        clientId: clientId,
        markStep: false,
      );
    });
  }

  /// Desde «Preparar el día»: abre el cobro del adelanto que esa cita espera.
  void _chargeDepositAhead(String appointmentId, String clientName) {
    setState(() {
      _charging = (
        origin: SaleOrigin.deposit(appointmentId),
        about: clientName,
      );
    });
  }

  /// Sus datos se han guardado: si la ficha ya está completa, el paso de la cita queda
  /// hecho; si no, se dice lo que sigue faltando.
  Future<void> _dataSaved(
    String appointmentId, {
    required bool complete,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final markStep = _completing?.markStep ?? true;
    setState(() => _completing = null);
    ref.invalidate(dayRemindersProvider);
    final agenda = ref.read(agendaControllerProvider.notifier);
    if (!complete || !markStep) {
      await agenda.reload();
      if (!complete) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.completeDataStillMissing)),
        );
      }
      return;
    }
    final failure = await agenda.completeRegistration(appointmentId);
    if (failure != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.completeDataError)));
    }
  }

  /// Abre, a pantalla completa, lo que se hace con la sesión de un servicio.
  void _openSession(
    SessionTask task,
    AgendaAppointment appointment,
    AppointmentService service,
  ) {
    setState(() {
      _session = (
        task: task,
        appointmentId: appointment.id,
        service: service,
        about:
            appointment.clientName ??
            AppLocalizations.of(context)
                .agendaWalkIn(ClientWords.of(context).singularTitle),
      );
    });
  }

  /// Cierra lo que se estaba haciendo con la sesión. La agenda ya se ha puesto al día al
  /// guardarlo: solo se dice lo que ha pasado.
  void _closeSession({String? message}) {
    setState(() => _session = null);
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  /// La agenda se pone al día ya, sin esperar a su siguiente consulta, y se dice lo que
  /// ha pasado.
  void _agendaChanged(String message, {SnackBarAction? action}) {
    ref.read(agendaControllerProvider.notifier).reload();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        // Con algo que tocar se le da tiempo, pero se va solo: si no, se quedaría tapando
        // el pie de la pantalla siguiente hasta que alguien lo quitara.
        duration: Duration(seconds: action == null ? 4 : 10),
        persist: false,
      ),
    );
  }

  /// Abre WhatsApp con el aviso, ya escrito, de cómo ha quedado la cita.
  Future<void> _notifyMoved(String appointmentId) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    var opened = false;
    try {
      final link = await ref
          .read(bookingGatewayProvider)
          .rescheduleNotice(appointmentId);
      opened = await ref.read(linkOpenerProvider)(link);
    } on BookingFailure {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.moveNotifyError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lock = ref.read(sessionControllerProvider.notifier).lock;
    final booking = _booking;
    final moving = _moving;
    final clientMode = _clientMode;
    final session = _session;
    final completing = _completing;
    final charging = _charging;
    final depositOf = _depositOf;
    return InactivityWatcher(
      timeout: Duration(minutes: widget.center.sessionLockMinutes),
      lockOnScreenOff: widget.center.lockOnScreenOff,
      screenOff: ref.watch(screenOffProvider),
      onTimeout: lock,
      // Con la tablet en manos de la clienta no hay bloqueo por inactividad: leer un
      // consentimiento lleva su tiempo, y desde el modo clienta no se llega a nada más.
      enabled: !widget.locked && clientMode == null,
      child: Scaffold(
        // «Nueva cita», «Mover la cita», lo de la sesión de un servicio y el modo clienta
        // tapan la agenda y la barra lateral, pero siguen dentro del marco: el bloqueo los
        // cubre y, al volver, todos menos el modo clienta están como se dejaron.
        body: Stack(
          children: [
            _frame(
              l10n,
              lock,
              booking == null &&
                  moving == null &&
                  clientMode == null &&
                  session == null &&
                  completing == null &&
                  charging == null &&
                  depositOf == null,
            ),
            // Debajo de la reserva: al reservar desde la lista, la reserva va encima.
            if (_waitlistOpen)
              Positioned.fill(
                child: WaitlistScreen(
                  today: ref.watch(
                    agendaControllerProvider.select((agenda) => agenda.today),
                  ),
                  fitting: _seeingFreed?.slot,
                  onClose: () => setState(() {
                    _waitlistOpen = false;
                    _seeingFreed = null;
                  }),
                  onBook: _bookFromWaitlist,
                ),
              ),
            if (booking != null)
              Positioned.fill(
                child: NewAppointmentFlow(
                  day: booking.day,
                  today: booking.today,
                  canRegister: _frontDesk,
                  client: booking.client,
                  waitlistEntryId: booking.waiting?.id,
                  walkIn: booking.walkIn,
                  preferredProfessionalId: booking.wanted?.professionalId,
                  preferredMinute: booking.wanted?.minute,
                  onClose: () => _closeBooking(booked: false),
                  onBooked: ({required walkIn}) =>
                      _closeBooking(booked: true, walkIn: walkIn),
                  onWaitlisted: _waitlisted,
                ),
              ),
            if (moving != null)
              Positioned.fill(
                child: MoveAppointmentFlow(
                  appointment: moving.appointment,
                  today: moving.today,
                  walkInLabel: l10n.agendaWalkIn(
                    ClientWords.of(context).singularTitle,
                  ),
                  onClose: () => setState(() => _moving = null),
                  onMoved: _moved,
                ),
              ),
            if (session != null)
              Positioned.fill(
                child: switch (session.task) {
                  SessionTask.photosBefore => SessionPhotosFlow(
                    appointmentId: session.appointmentId,
                    service: session.service,
                    about: session.about,
                    onClose: _closeSession,
                  ),
                  SessionTask.close => FinishServiceFlow(
                    appointmentId: session.appointmentId,
                    service: session.service,
                    about: session.about,
                    finishing: session.service.status == LineStatus.inProgress,
                    onClose: _closeSession,
                    onDone: (message) => _closeSession(message: message),
                  ),
                },
              ),
            if (completing != null)
              Positioned.fill(
                child: ClientDataFlow(
                  clientId: completing.clientId,
                  frontDesk: _frontDesk,
                  onClose: () => setState(() => _completing = null),
                  onSaved: ({required complete}) =>
                      _dataSaved(completing.appointmentId, complete: complete),
                ),
              ),
            if (charging != null)
              Positioned.fill(
                child: SaleFlow(
                  origin: charging.origin,
                  about: charging.about,
                  canVoid: _admin,
                  onClose: _closeCharge,
                  onPaid: _closeCharge,
                ),
              ),
            if (depositOf != null)
              Positioned.fill(
                child: DepositOutcomeFlow(
                  appointmentId: depositOf.appointmentId,
                  about: depositOf.about,
                  ending: depositOf.ending,
                  canRefund: _admin,
                  onClose: () => setState(() => _depositOf = null),
                ),
              ),
            if (clientMode != null)
              Positioned.fill(
                child: ClientModeFlow(
                  appointmentId: clientMode.appointmentId,
                  clientId: clientMode.clientId,
                  centerName: widget.center.tradeName,
                  onReturn: _closeClientMode,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _frame(AppLocalizations l10n, VoidCallback lock, bool visible) {
    final sections = AppSection.of(_roles);
    final viewer = AgendaViewer(
      employeeId: widget.employee.id,
      frontDesk: _frontDesk,
      clinicalPermission: widget.employee.clinicalPermission,
      charges: widget.employee.chargingPermission,
    );
    return Row(
      children: [
        Container(
          width: 88,
          color: AppColors.graphite,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              for (final section in sections) ...[
                _RailButton(
                  icon: switch (section) {
                    AppSection.myDay => Icons.wb_sunny_outlined,
                    AppSection.agenda => Icons.calendar_today_outlined,
                    AppSection.reminders => Icons.chat_bubble_outline,
                    AppSection.clients => Icons.people_outline,
                    AppSection.cash => Icons.point_of_sale_outlined,
                    AppSection.settings => Icons.tune,
                  },
                  label: switch (section) {
                    AppSection.myDay => l10n.sectionMyDay,
                    AppSection.agenda => l10n.sectionAgenda,
                    AppSection.reminders => l10n.sectionReminders,
                    AppSection.clients => ClientWords.of(context).pluralTitle,
                    AppSection.cash => l10n.sectionCash,
                    AppSection.settings => l10n.sectionSettings,
                  },
                  selected: _section == section,
                  onPressed: () => setState(() {
                    _chose = true;
                    _section = section;
                  }),
                ),
                const SizedBox(height: 6),
              ],
              const Spacer(),
              _LockButton(
                name: widget.employee.fullName,
                label: l10n.lockAction,
                onPressed: lock,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.center.suspended)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: NoticeBanner(
                    text: l10n.suspendedBanner,
                    blocking: false,
                  ),
                ),
              if (_freed case final freed?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: FreedSlotBanner(
                    when: freed.slot.when,
                    fitting: freed.slot.ids.length,
                    onSee: () => setState(() {
                      _seeingFreed = freed;
                      _freed = null;
                      _waitlistOpen = true;
                    }),
                    onDismiss: () => setState(() => _freed = null),
                  ),
                ),
              Expanded(
                // Todas las secciones siguen montadas: al volver a una, está como se
                // dejó.
                child: IndexedStack(
                  index: sections.indexOf(_section),
                  children: [
                    for (final section in sections)
                      switch (section) {
                        AppSection.myDay => MyDayScreen(
                          active:
                              visible &&
                              !widget.locked &&
                              _section == AppSection.myDay,
                          viewer: viewer,
                          writes:
                              widget.center.clinicalRecord &&
                              widget.employee.clinicalPermission,
                          onNewAppointment: _canBook
                              ? _startBookingToday
                              : null,
                          onAttendNow: _canBook ? _startAttending : null,
                          // La caja, solo a quien la lleva; tocarla lleva a ella.
                          cash: _frontDesk
                              ? ({required dayOver}) => CashGlance(
                                  dayOver: dayOver,
                                  onOpen: () => setState(() {
                                    _chose = true;
                                    _section = AppSection.cash;
                                  }),
                                )
                              : null,
                          onMoveAppointment: _canBook ? _startMoving : null,
                          onHandOver: _handOver,
                          onCompleteData: _completeData,
                          onCharge: _canCharge ? _charge : null,
                          onDepositLeft: _frontDesk ? _depositLeft : null,
                          onSlotFreed: _appointmentLeft,
                          onSession: _openSession,
                          // Su horario está con lo de su cuenta, en Ajustes.
                          onSchedule: () => setState(() {
                            _chose = true;
                            _accountVisits++;
                            _section = AppSection.settings;
                          }),
                        ),
                        AppSection.agenda => AgendaScreen(
                          active:
                              visible &&
                              !widget.locked &&
                              _section == AppSection.agenda,
                          viewer: viewer,
                          onNewAppointment: _canBook ? _startBooking : null,
                          onBookAt: _canBook ? _startBookingAt : null,
                          onAttendNow: _canBook ? _startAttending : null,
                          onWaitlist: _frontDesk
                              ? () => setState(() => _waitlistOpen = true)
                              : null,
                          onSlotFreed: _appointmentLeft,
                          onMoveAppointment: _canBook ? _startMoving : null,
                          onHandOver: _handOver,
                          onCompleteData: _completeData,
                          onCharge: _canCharge ? _charge : null,
                          onDepositLeft: _frontDesk ? _depositLeft : null,
                          onSession: _openSession,
                        ),
                        AppSection.reminders => RemindersScreen(
                          active:
                              visible &&
                              !widget.locked &&
                              _section == AppSection.reminders,
                          onCompleteData: _completeAhead,
                          onChargeDeposit: _chargeDepositAhead,
                        ),
                        AppSection.clients => ClientsScreen(
                          viewer: ClientsViewer(
                            frontDesk: _frontDesk,
                            admin: _admin,
                            clinicalPermission:
                                widget.employee.clinicalPermission,
                            clinicalRecord: widget.center.clinicalRecord,
                            clinicalPhotos: widget.center.clinicalPhotos,
                            currency: widget.center.currency,
                          ),
                          onBook: _canBook ? _bookFor : null,
                          // El archivo de una clienta sale en la lista de copias, que
                          // se vuelve a leer por si ya estaba abierta.
                          onSeeExports: () {
                            ref.invalidate(dataExportsProvider);
                            setState(() {
                              _dataExportsVisits++;
                              _section = AppSection.settings;
                            });
                          },
                        ),
                        AppSection.cash => CashScreen(
                          active:
                              visible &&
                              !widget.locked &&
                              _section == AppSection.cash,
                          walkInLabel: l10n.agendaWalkIn(
                            ClientWords.of(context).singularTitle,
                          ),
                          canVoid: _admin,
                          // Cobrada una cita, la agenda la enseña pagada.
                          onPaid: () => ref
                              .read(agendaControllerProvider.notifier)
                              .reload(),
                        ),
                        AppSection.settings => SettingsScreen(
                          admin: _admin,
                          dataExportsVisits: _dataExportsVisits,
                          setupVisits: _setupVisits,
                          accountVisits: _accountVisits,
                          account: SessionHomeScreen(
                            employee: widget.employee,
                            center: widget.center,
                            schedule: OwnSchedule(
                              employeeId: widget.employee.id,
                            ),
                          ),
                          onBusinessChanged: () => ref
                              .read(sessionControllerProvider.notifier)
                              .refreshCenter(),
                          screenLock: ScreenLock(
                            minutes: widget.center.sessionLockMinutes,
                            onScreenOff: widget.center.lockOnScreenOff,
                          ),
                          // Esta tablet lo aplica ya; las demás, al entrar.
                          onScreenLockChanged: () => ref
                              .read(sessionControllerProvider.notifier)
                              .refreshCenter(),
                          onScheduleChanged: () => ref
                              .read(agendaControllerProvider.notifier)
                              .reload(),
                          currency: widget.center.currency,
                          // La caja tiene leídos los productos que vende.
                          onCatalogChanged: () =>
                              ref.invalidate(productsProvider),
                          clinicalRecord: widget.center.clinicalRecord,
                          clinicalPhotos: widget.center.clinicalPhotos,
                          // Con otra persona que atienda, o una menos, cambia por
                          // dónde empieza quien además lleva el mostrador.
                          onTeamChanged: () {
                            ref.invalidate(attendingCountProvider);
                            ref
                                .read(agendaControllerProvider.notifier)
                                .reload();
                          },
                          // La caja y la ficha de la clienta los tienen leídos.
                          onPaymentMethodsChanged: () => ref
                            ..invalidate(paymentMethodsProvider)
                            ..invalidate(creditRefundMethodsProvider),
                        ),
                      },
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.white : AppColors.onGraphiteMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.graphiteRaised : AppColors.graphite,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 64,
            height: 60,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LockButton extends StatelessWidget {
  const _LockButton({
    required this.name,
    required this.label,
    required this.onPressed,
  });

  final String name;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$name. $label',
      excludeSemantics: true,
      child: Material(
        color: AppColors.graphite,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 64,
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InitialsAvatar(name: name, size: 34),
                const SizedBox(height: 5),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onGraphiteMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
