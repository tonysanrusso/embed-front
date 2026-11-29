import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/appointment_to_move.dart';
import '../domain/model/booking_failure.dart';
import '../domain/model/booking_slot.dart';
import '../domain/model/move_line.dart';
import '../domain/port/booking_gateway.dart';
import 'booking_ports.dart';
import 'move_state.dart';

/// Una por cita que se mueve: quien abre el flujo guarda la cita y la pasa siempre igual.
final moveControllerProvider = NotifierProvider.autoDispose
    .family<MoveController, MoveState, AppointmentToMove>(MoveController.new);

/// Lleva «Cambiar la cita»: sus servicios, el día, la hora y el cambio en sí.
///
/// Las horas y los precios los da el servidor, que cuenta como libre el hueco que la cita
/// ocupa hoy y deja a cada servicio que sigue igual el precio con el que se reservó. Cada
/// vez que cambian los servicios o el día se le vuelve a preguntar.
class MoveController extends Notifier<MoveState> {
  MoveController(this._appointment);

  final AppointmentToMove _appointment;
  int _searches = 0;

  BookingGateway get _gateway => ref.read(bookingGatewayProvider);

  @override
  MoveState build() {
    unawaited(_loadCatalog());
    unawaited(_search(_appointment.day, _appointment.lines));
    return MoveState(
      day: _appointment.day,
      lines: _appointment.lines,
      searching: true,
    );
  }

  /// Se le ha cambiado, quitado o añadido algún servicio.
  bool get linesChanged => _appointment.changedBy(state.lines);

  void addLine(MoveLine line) => _changeLines([...state.lines, line]);

  /// Pone [line] en el sitio de un servicio de la cita: sigue siendo el mismo servicio de
  /// la cita, con otra cosa.
  void replaceLine(int index, MoveLine line) => _changeLines(
    [...state.lines]..[index] = line.inPlaceOf(state.lines[index]),
  );

  /// Quita un servicio. A la cita le queda siempre al menos uno.
  void removeLine(int index) {
    if (state.lines.length > 1) {
      _changeLines([...state.lines]..removeAt(index));
    }
  }

  Future<void> showDay(DateTime day) {
    state = state.copyWith(
      day: day,
      searching: true,
      slot: null,
      goneMinute: null,
      failure: null,
    );
    return _search(day, state.lines);
  }

  void pickSlot(BookingSlot slot) => state = state.copyWith(slot: slot);

  /// Deja de proponer horas cercanas y vuelve a enseñar todas las del día.
  void showAllSlots() => state = state.copyWith(goneMinute: null);

  Future<void> retry() => showDay(state.day);

  /// Hay algo que guardar: una hora elegida que no es la que ya tiene, o la misma con
  /// otros servicios; y no hay nada en marcha.
  bool get canMove {
    final slot = state.slot;
    return slot != null &&
        !state.searching &&
        !state.submitting &&
        (linesChanged || !_appointment.isAt(state.day, slot.startMinute));
  }

  /// Deja la cita con sus servicios de ahora en la hora elegida. Si otra tablet ocupó esa
  /// hora mientras tanto, la cita se queda como estaba y se proponen las más cercanas.
  Future<void> move() async {
    final slot = state.slot;
    if (slot == null || !canMove) {
      return;
    }
    state = state.copyWith(submitting: true, failure: null);
    try {
      await _gateway.move(
        appointment: _appointment,
        lines: state.lines,
        slot: slot,
      );
      if (ref.mounted) {
        state = state.copyWith(submitting: false, moved: true);
      }
    } on BookingFailure catch (failure) {
      if (!ref.mounted) {
        return;
      }
      if (failure.reason == BookingFailureReason.slotGone) {
        state = state.copyWith(
          submitting: false,
          searching: true,
          slot: null,
          goneMinute: slot.startMinute,
        );
        await _search(state.day, state.lines);
      } else {
        state = state.copyWith(submitting: false, failure: failure);
      }
    }
  }

  /// Pide las horas de [day] a las que cabe la cita con [lines]. Se le dicen los
  /// servicios porque la primera vez se piden antes de que haya estado que leer.
  Future<void> _search(DateTime day, List<MoveLine> lines) async {
    final search = ++_searches;
    try {
      final offer = await _gateway.findMoveSlots(
        day: day,
        appointment: _appointment,
        lines: lines,
      );
      // Si mientras tanto se ha pasado a otro día o a otros servicios, esta respuesta ya
      // no interesa.
      if (ref.mounted && search == _searches) {
        state = state.copyWith(
          offer: offer,
          searching: false,
          // Si lo que cambia son los servicios y la cita sigue cabiendo donde estaba, su
          // hora queda elegida: no hay que buscarla. Mientras se proponen horas cercanas
          // a una que se ocupó, no se elige ninguna por ella.
          slot:
              linesChanged &&
                  day == _appointment.day &&
                  state.goneMinute == null
              ? offer.slotAt(_appointment.startMinute)
              : state.slot,
        );
      }
    } on BookingFailure catch (failure) {
      if (ref.mounted && search == _searches) {
        state = state.copyWith(searching: false, failure: failure);
      }
    }
  }

  /// Con otros servicios, las horas y los precios son otros: se vuelven a pedir, y la hora
  /// que hubiera elegida se suelta.
  void _changeLines(List<MoveLine> lines) {
    state = state.copyWith(
      lines: lines,
      searching: true,
      slot: null,
      goneMinute: null,
      failure: null,
    );
    unawaited(_search(state.day, lines));
  }

  /// Lo que hace falta para cambiar un servicio o añadir otro. Si no se puede cargar, la
  /// cita se puede seguir moviendo: no es un fallo que enseñar.
  Future<void> _loadCatalog() async {
    try {
      final catalog = await _gateway.loadCatalog();
      if (ref.mounted) {
        state = state.copyWith(catalog: catalog);
      }
    } on BookingFailure {
      // Sin catálogo los servicios no se pueden cambiar; mover, sí.
    }
  }
}
