import '../domain/model/client_list_item.dart';
import '../domain/model/clients_failure.dart';

/// Lo que muestra la búsqueda de clientas.
class ClientSearchState {
  const ClientSearchState({
    this.text = '',
    this.items = const [],
    this.total,
    this.loading = false,
    this.failure,
  });

  /// Lo que se está buscando; vacío para verlas todas.
  final String text;

  /// Las clientas encontradas hasta ahora, por nombre.
  final List<ClientListItem> items;

  /// Cuántas hay en total con ese texto; `null` hasta que llega la primera respuesta.
  final int? total;

  /// Se está pidiendo un tramo, el primero o el siguiente.
  final bool loading;

  /// Por qué no se ha podido cargar el último tramo pedido.
  final ClientsFailure? failure;

  /// Quedan clientas por traer.
  bool get hasMore => total != null && items.length < total!;
}
