import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/clients_failure.dart';
import '../domain/port/clients_gateway.dart';
import 'client_search_state.dart';
import 'clients_ports.dart';

final clientSearchControllerProvider =
    NotifierProvider.autoDispose<ClientSearchController, ClientSearchState>(
      ClientSearchController.new,
    );

/// Lleva la búsqueda de clientas: qué se busca, lo encontrado y cómo traer más.
class ClientSearchController extends Notifier<ClientSearchState> {
  /// La última petición hecha: una respuesta que llega tarde, de una búsqueda anterior, no
  /// pisa lo que ya se ve.
  int _request = 0;

  /// El último tramo traído de la búsqueda en curso; el primero es el cero.
  int _page = 0;

  ClientsGateway get _gateway => ref.read(clientsGatewayProvider);

  @override
  ClientSearchState build() {
    // La primera carga arranca cuando el estado inicial ya está puesto: lo lee.
    unawaited(Future.microtask(() => _load('')));
    return const ClientSearchState(loading: true);
  }

  /// Busca [text]; vacío, las enseña todas.
  Future<void> search(String text) => _load(text.trim());

  /// Vuelve a pedir lo que falló.
  Future<void> retry() => state.items.isEmpty ? _load(state.text) : loadMore();

  /// Trae el siguiente tramo de la misma búsqueda.
  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) {
      return;
    }
    final request = ++_request;
    final text = state.text;
    final items = state.items;
    state = ClientSearchState(
      text: text,
      items: items,
      total: state.total,
      loading: true,
    );
    try {
      final page = await _gateway.search(text, page: _page + 1);
      if (ref.mounted && request == _request) {
        _page++;
        state = ClientSearchState(
          text: text,
          items: [...items, ...page.items],
          total: page.total,
        );
      }
    } on ClientsFailure catch (failure) {
      if (ref.mounted && request == _request) {
        state = ClientSearchState(
          text: text,
          items: items,
          total: state.total,
          failure: failure,
        );
      }
    }
  }

  Future<void> _load(String text) async {
    final request = ++_request;
    state = ClientSearchState(
      text: text,
      // Mientras llega lo nuevo se sigue viendo lo anterior.
      items: state.items,
      total: state.total,
      loading: true,
    );
    try {
      final page = await _gateway.search(text, page: 0);
      if (ref.mounted && request == _request) {
        _page = 0;
        state = ClientSearchState(
          text: text,
          items: page.items,
          total: page.total,
        );
      }
    } on ClientsFailure catch (failure) {
      if (ref.mounted && request == _request) {
        state = ClientSearchState(text: text, failure: failure);
      }
    }
  }
}
