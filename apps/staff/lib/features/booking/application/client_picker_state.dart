import '../domain/model/booking_failure.dart';
import '../domain/model/client_summary.dart';
import 'client_form_error.dart';

const _keep = Object();

/// Lo que muestra el primer paso de la reserva: para quién es la cita.
class ClientPickerState {
  const ClientPickerState({
    this.query = '',
    this.searching = false,
    this.results = const [],
    this.duplicates = const [],
    this.registering = false,
    this.formError,
    this.failure,
  });

  /// El texto que se está buscando, ya sin espacios sobrantes.
  final String query;

  /// Hay una búsqueda en marcha.
  final bool searching;

  /// Clientas que coinciden con [query].
  final List<ClientSummary> results;

  /// Clientas que ya tienen el teléfono con el que se quiere dar de alta otra. Mientras
  /// no está vacía, el alta espera a que se elija una de ellas o se confirme que es otra
  /// persona.
  final List<ClientSummary> duplicates;

  /// Se está dando de alta la clienta.
  final bool registering;

  final ClientFormError? formError;
  final BookingFailure? failure;

  /// Se ha escrito lo bastante como para buscar.
  bool get hasQuery => query.length >= 2;

  ClientPickerState copyWith({
    String? query,
    bool? searching,
    List<ClientSummary>? results,
    List<ClientSummary>? duplicates,
    bool? registering,
    Object? formError = _keep,
    Object? failure = _keep,
  }) => ClientPickerState(
    query: query ?? this.query,
    searching: searching ?? this.searching,
    results: results ?? this.results,
    duplicates: duplicates ?? this.duplicates,
    registering: registering ?? this.registering,
    formError: identical(formError, _keep)
        ? this.formError
        : formError as ClientFormError?,
    failure: identical(failure, _keep)
        ? this.failure
        : failure as BookingFailure?,
  );
}
