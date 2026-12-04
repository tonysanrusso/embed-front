import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../domain/model/booking_line.dart';
import '../domain/model/client_summary.dart';
import 'client_step.dart';
import 'services_step.dart';

/// «Nueva cita», de principio a fin: primero para quién es y después qué se va a hacer y
/// cuándo. Ocupa toda la pantalla, por encima de la agenda.
class NewAppointmentFlow extends StatefulWidget {
  const NewAppointmentFlow({
    required this.day,
    required this.today,
    required this.canRegister,
    required this.onClose,
    required this.onBooked,
    required this.onWaitlisted,
    this.client,
    this.waitlistEntryId,
    this.walkIn = false,
    this.preferredProfessionalId,
    this.preferredMinute,
    super.key,
  });

  /// Se abre desde un rato libre de la agenda: con quién se quiere y a qué hora, en
  /// minutos desde la medianoche de la sede. `null` si se abre con el botón.
  final String? preferredProfessionalId;
  final int? preferredMinute;

  /// Es «Atender ahora»: alguien que ha llegado sin cita. Es para hoy, puede no dejar
  /// sus datos, y la cita nace ya llegada. Si ahora no cabe, puede pasar a ser una cita
  /// para más tarde.
  final bool walkIn;

  /// La clienta para la que se reserva, si ya se sabe: viene de la lista de espera o de
  /// su ficha, y se va derecho a elegir el servicio y la hora.
  final ClientSummary? client;

  /// La entrada de la lista de espera para la que se reserva.
  final String? waitlistEntryId;

  /// No cabía y la clienta ha quedado apuntada en la lista de espera.
  final VoidCallback onWaitlisted;

  /// El día que se estaba viendo en la agenda: la cita se abre para ese día.
  final DateTime day;

  /// Hoy en la sede. No se reserva antes.
  final DateTime today;

  /// Se sale sin reservar.
  final VoidCallback onClose;

  /// Quien reserva puede dar de alta clientas nuevas.
  final bool canRegister;

  /// La cita ha quedado reservada. [walkIn]: es una atención sin cita; si empezó como tal
  /// y pasó a ser una cita para más tarde, ya no.
  final void Function({required bool walkIn}) onBooked;

  @override
  State<NewAppointmentFlow> createState() => _NewAppointmentFlowState();
}

class _NewAppointmentFlowState extends State<NewAppointmentFlow> {
  late ClientSummary? _client = widget.client;

  /// Se sigue sin ficha: es alguien de paso.
  bool _anonymous = false;

  /// Es una atención sin cita; deja de serlo si se le da cita para más tarde.
  late bool _walkIn = widget.walkIn;

  /// Lo que se traía de la atención sin cita al pasar a darle cita.
  List<BookingLine> _carried = const [];
  String _carriedNotes = '';

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final client = _client;
    // Una agenda que se estaba viendo en un día pasado abre la cita para hoy.
    final day = widget.day.isBefore(widget.today) ? widget.today : widget.day;
    return ColoredBox(
      color: AppColors.stone,
      child: client == null && !_anonymous
          ? ClientStep(
              about: DateFormat.MMMMEEEEd(locale).format(day),
              canRegister: widget.canRegister,
              onPicked: (picked) => setState(() => _client = picked),
              onAnonymous: _walkIn
                  ? () => setState(() => _anonymous = true)
                  : null,
              onClose: widget.onClose,
            )
          : ServicesStep(
              // Al darle cita es otra reserva: empieza de nuevo, con lo que se traía.
              key: ValueKey(_walkIn),
              client: client,
              walkIn: _walkIn,
              initialLines: _carried,
              initialNotes: _carriedNotes,
              onBookLater: _walkIn
                  ? (lines, notes) => setState(() {
                      _walkIn = false;
                      _carried = lines;
                      _carriedNotes = notes;
                    })
                  : null,
              day: day,
              firstDay: widget.today,
              preferredProfessionalId: widget.preferredProfessionalId,
              preferredMinute: widget.preferredMinute,
              // Con la clienta ya dada no hay paso anterior: atrás es salir.
              onBack: widget.client == null
                  ? () => setState(() {
                      _client = null;
                      _anonymous = false;
                      // Lo que se traía era para esa clienta.
                      _carried = const [];
                      _carriedNotes = '';
                    })
                  : widget.onClose,
              onBooked: () => widget.onBooked(walkIn: _walkIn),
              onWaitlisted: widget.onWaitlisted,
              waitlistEntryId: widget.waitlistEntryId,
            ),
    );
  }
}
