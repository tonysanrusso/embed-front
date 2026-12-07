import '../../../core/phone/phone_prefix.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/booking_failure.dart';
import '../domain/model/client_summary.dart';
import '../domain/model/phone_number.dart';
import '../domain/port/booking_gateway.dart';
import 'booking_ports.dart';
import 'client_form_error.dart';
import 'client_picker_state.dart';

final clientPickerControllerProvider =
    NotifierProvider.autoDispose<ClientPickerController, ClientPickerState>(
      ClientPickerController.new,
    );

/// Lleva el primer paso de la reserva: buscar a la clienta o darla de alta con lo mínimo.
class ClientPickerController extends Notifier<ClientPickerState> {
  // Se espera a que deje de escribir para no lanzar una búsqueda por letra.
  static const _typingPause = Duration(milliseconds: 300);

  Timer? _pause;
  int _searches = 0;

  BookingGateway get _gateway => ref.read(bookingGatewayProvider);

  @override
  ClientPickerState build() {
    ref.onDispose(() => _pause?.cancel());
    return const ClientPickerState();
  }

  /// Busca clientas por nombre, teléfono o documento según se escribe.
  void search(String text) {
    final query = text.trim();
    if (query == state.query) {
      return;
    }
    _pause?.cancel();
    final search = ++_searches;
    state = state.copyWith(
      query: query,
      searching: query.length >= 2,
      results: query.length >= 2 ? null : const [],
      failure: null,
    );
    if (state.hasQuery) {
      _pause = Timer(_typingPause, () => unawaited(_run(search, query)));
    }
  }

  /// Da de alta a la clienta con el registro básico y la devuelve.
  ///
  /// Si ya hay alguien con ese teléfono no la da de alta: deja el aviso en el estado y
  /// devuelve `null`, hasta que se llame de nuevo con [confirmedNew].
  Future<ClientSummary?> register({
    required String fullName,
    required String phone,
    bool confirmedNew = false,
  }) async {
    // Con un alta en marcha no se empieza otra: «hecho» en el teclado y el botón, o dos
    // toques seguidos, darían de alta dos veces a la misma persona.
    if (state.registering) {
      return null;
    }
    final name = fullName.trim();
    // Sin prefijo, el del país del centro: casi todos los números son de ahí.
    final number = PhoneNumber.normalize(
      withCountryPrefix(phone, ref.read(phonePrefixProvider)),
    );
    if (name.isEmpty || number == null) {
      state = state.copyWith(
        formError: name.isEmpty
            ? ClientFormError.nameRequired
            : ClientFormError.phoneInvalid,
      );
      return null;
    }
    state = state.copyWith(registering: true, formError: null, failure: null);
    try {
      if (!confirmedNew) {
        final duplicates = await _gateway.findDuplicates(number);
        if (duplicates.isNotEmpty) {
          if (ref.mounted) {
            state = state.copyWith(registering: false, duplicates: duplicates);
          }
          return null;
        }
      }
      final client = await _gateway.registerClient(
        fullName: name,
        phone: number,
      );
      if (ref.mounted) {
        state = state.copyWith(registering: false, duplicates: const []);
      }
      return client;
    } on BookingFailure catch (failure) {
      if (ref.mounted) {
        state = state.copyWith(registering: false, failure: failure);
      }
      return null;
    }
  }

  /// Al cambiar los datos del alta, el aviso de teléfono repetido ya no aplica.
  void formChanged() {
    if (state.duplicates.isNotEmpty || state.formError != null) {
      state = state.copyWith(duplicates: const [], formError: null);
    }
  }

  Future<void> _run(int search, String query) async {
    try {
      final results = await _gateway.searchClients(query);
      // Si mientras tanto se ha escrito otra cosa, esta respuesta ya no interesa.
      if (ref.mounted && search == _searches) {
        state = state.copyWith(searching: false, results: results);
      }
    } on BookingFailure catch (failure) {
      if (ref.mounted && search == _searches) {
        state = state.copyWith(
          searching: false,
          results: const [],
          failure: failure,
        );
      }
    }
  }
}
