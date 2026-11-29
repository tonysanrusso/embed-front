import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/booking_failure.dart';
import '../domain/model/booking_line.dart';
import '../domain/model/booking_series.dart';
import '../domain/model/booking_slot.dart';
import '../domain/port/booking_gateway.dart';
import 'booking_ports.dart';
import 'draft_state.dart';

/// La cita que se prepara: para qué clienta y qué día se abre. Con [walkIn] es una
/// atención sin cita: es para hoy, y la clienta puede ser de paso (`clientId` a `null`).
/// [wantedMinute]: la hora que se tocó en la agenda, si se abrió desde un rato libre.
typedef DraftKey = ({
  String? clientId,
  DateTime day,
  bool walkIn,
  int? wantedMinute,
});

final draftControllerProvider = NotifierProvider.autoDispose
    .family<DraftController, DraftState, DraftKey>(DraftController.new);

/// Lleva el segundo paso de la reserva: los servicios de la cita, el día, la hora y la
/// reserva en sí.
///
/// Cada vez que cambian los servicios o el día vuelve a preguntar al servidor a qué horas
/// cabe la cita y cuánto costaría: esas reglas son suyas, aquí solo se muestran.
class DraftController extends Notifier<DraftState> {
  DraftController(this._key);

  final DraftKey _key;
  int _searches = 0;

  BookingGateway get _gateway => ref.read(bookingGatewayProvider);

  @override
  DraftState build() {
    unawaited(_loadCatalog());
    return DraftState(day: _key.day, wantedMinute: _key.wantedMinute);
  }

  void addLine(BookingLine line) => _changeLines([...state.lines, line]);

  /// Empieza ya con estos servicios: los de una atención sin cita que pasa a ser una cita
  /// para otro día.
  void startWith(List<BookingLine> lines) => _changeLines(lines);

  void replaceLine(int index, BookingLine line) =>
      _changeLines([...state.lines]..[index] = line);

  void removeLine(int index) => _changeLines([...state.lines]..removeAt(index));

  Future<void> showDay(DateTime day) {
    // La hora que se tocó en la agenda era de su día: en otro ya no se busca.
    state = state.copyWith(
      day: day,
      wantedMinute: day == _key.day ? _key.wantedMinute : null,
    );
    return _search();
  }

  void pickSlot(BookingSlot slot) => state = state.copyWith(slot: slot);

  /// La cita se repite así, o es una sola si es `null`.
  void repeat(Repeat? repeat) => state = state.copyWith(repeat: repeat);

  /// Deja de proponer horas cercanas y vuelve a enseñar todas las del día.
  void showAllSlots() => state = state.copyWith(goneMinute: null);

  /// Vuelve a cargar lo que falló: el catálogo o los huecos.
  Future<void> retry() {
    state = state.copyWith(failure: null);
    return state.catalog == null ? _loadCatalog() : _search();
  }

  /// Reserva la cita en la hora elegida.
  ///
  /// Si otra tablet ocupó esa hora mientras tanto, la cita no se guarda: se vuelven a
  /// pedir los huecos y se proponen los más cercanos.
  ///
  /// [waitlistEntryId]: la cita es para alguien que esperaba un hueco. Reservada, sale de
  /// la lista de espera, enlazada con su cita.
  Future<void> book({String? notes, String? waitlistEntryId}) async {
    final slot = state.slot;
    if (slot == null || !state.canBook) {
      return;
    }
    state = state.copyWith(submitting: true, failure: null);
    final text = notes == null || notes.trim().isEmpty ? null : notes.trim();
    final clientId = _key.clientId;
    final repeat = state.repeat;
    try {
      final String appointmentId;
      BookingSeries? series;
      if (_key.walkIn) {
        appointmentId = await _gateway.attendNow(
          clientId: clientId,
          lines: state.lines,
          slot: slot,
          notes: text,
        );
      } else if (repeat != null) {
        series = await _gateway.bookSeries(
          // Solo una atención sin cita puede no tener clienta.
          clientId: clientId!,
          lines: state.lines,
          slot: slot,
          repeat: repeat,
          notes: text,
        );
        appointmentId = series.firstAppointmentId;
      } else {
        appointmentId = await _gateway.book(
          clientId: clientId!,
          lines: state.lines,
          slot: slot,
          notes: text,
        );
      }
      if (waitlistEntryId != null) {
        try {
          await _gateway.markWaitlistBooked(waitlistEntryId, appointmentId);
        } on BookingFailure {
          // La cita ya está reservada: que no se haya podido sacar de la lista no la
          // deshace. Sigue en la lista, y se quita a mano.
        }
        ref.invalidate(waitlistProvider);
      }
      if (ref.mounted) {
        // Una serie se enseña antes de cerrar: hay que ver cuáles no cabían.
        state = state.copyWith(
          submitting: false,
          booked: series == null,
          series: series,
        );
      }
    } on BookingFailure catch (failure) {
      if (!ref.mounted) {
        return;
      }
      if (failure.reason == BookingFailureReason.slotGone) {
        state = state.copyWith(submitting: false, goneMinute: slot.startMinute);
        await _search();
      } else if (failure.reason == BookingFailureReason.walkInNoLongerNow) {
        // Las horas de «ahora» ya son otras: se buscan de nuevo y se dice por qué.
        state = state.copyWith(submitting: false);
        await _search();
        if (ref.mounted) {
          state = state.copyWith(failure: failure);
        }
      } else {
        state = state.copyWith(submitting: false, failure: failure);
      }
    }
  }

  /// La cita no cabe ese día: apunta a la clienta en la lista de espera para su primer
  /// servicio, entre esos dos días. [notes] es lo que recepción quiere recordar.
  Future<void> waitlist({
    required DateTime from,
    required DateTime to,
    String? notes,
  }) async {
    if (state.lines.isEmpty || state.submitting) {
      return;
    }
    state = state.copyWith(submitting: true, failure: null);
    try {
      await _gateway.addToWaitlist(
        // La lista de espera es de quien reserva, que siempre tiene ficha.
        clientId: _key.clientId!,
        line: state.lines.first,
        from: from,
        to: to,
        notes: notes == null || notes.trim().isEmpty ? null : notes.trim(),
      );
      ref.invalidate(waitlistProvider);
      if (ref.mounted) {
        state = state.copyWith(submitting: false, waitlisted: true);
      }
    } on BookingFailure catch (failure) {
      if (ref.mounted) {
        state = state.copyWith(submitting: false, failure: failure);
      }
    }
  }

  Future<void> _loadCatalog() async {
    try {
      final catalog = await _gateway.loadCatalog();
      if (ref.mounted) {
        state = state.copyWith(catalog: catalog);
      }
    } on BookingFailure catch (failure) {
      if (ref.mounted) {
        state = state.copyWith(failure: failure);
      }
    }
  }

  void _changeLines(List<BookingLine> lines) {
    state = state.copyWith(lines: lines, goneMinute: null);
    unawaited(_search());
  }

  /// Pide los huecos de la cita tal y como está. La hora que hubiera elegida se suelta:
  /// puede que ya no valga.
  Future<void> _search() async {
    final search = ++_searches;
    if (state.lines.isEmpty) {
      state = state.copyWith(
        offer: null,
        slot: null,
        searching: false,
        failure: null,
      );
      return;
    }
    state = state.copyWith(searching: true, slot: null, failure: null);
    try {
      final offer = await _gateway.findSlots(
        day: state.day,
        clientId: _key.clientId,
        lines: state.lines,
        fromNow: _key.walkIn,
      );
      // Si mientras tanto la cita ha cambiado, esta respuesta ya no interesa.
      if (ref.mounted && search == _searches) {
        state = state.copyWith(
          offer: offer,
          searching: false,
          // Quien llega sin cita quiere que la atiendan ya: si cabe, queda elegido. Y
          // si se abrió desde un rato libre de la agenda, esa hora, si la cita cabe ahí.
          slot: offer.startsNow
              ? offer.slots.first
              : offer.slotAt(state.wantedMinute),
        );
      }
    } on BookingFailure catch (failure) {
      if (ref.mounted && search == _searches) {
        state = state.copyWith(searching: false, failure: failure);
      }
    }
  }
}
