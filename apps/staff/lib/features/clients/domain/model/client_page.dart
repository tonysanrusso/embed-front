import 'client_list_item.dart';

/// Un tramo del resultado de una búsqueda de clientas, por nombre.
class ClientPage {
  const ClientPage({required this.items, required this.total});

  final List<ClientListItem> items;

  /// Cuántas clientas hay en total con ese texto, estén o no en este tramo.
  final int total;
}
