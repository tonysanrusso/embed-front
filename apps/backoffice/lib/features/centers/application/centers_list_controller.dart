import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_row.dart';
import '../domain/model/center_status.dart';
import '../domain/model/centers_failure.dart';
import '../domain/model/new_center.dart';
import 'centers_ports.dart';

/// Lo que enseña la lista de centros.
class CentersListState {
  const CentersListState({
    this.status,
    this.text = '',
    this.rows = const [],
    this.hasMore = false,
    this.loading = false,
    this.failure,
  });

  /// El estado por el que se filtra; `null` para todos.
  final CenterStatus? status;

  /// Lo que se busca en el nombre o en el correo de quien lo lleva.
  final String text;
  final List<CenterRow> rows;
  final bool hasMore;

  /// Se está pidiendo un tramo.
  final bool loading;

  /// Por qué no se ha podido cargar.
  final CentersFailure? failure;
}

final centersListControllerProvider =
    NotifierProvider.autoDispose<CentersListController, CentersListState>(
      CentersListController.new,
    );

/// Lleva la lista de centros: el filtro, la búsqueda y sus tramos. Y el alta, que la
/// cambia.
class CentersListController extends Notifier<CentersListState> {
  int _page = 0;
  int _requests = 0;

  @override
  CentersListState build() {
    Future.microtask(reload);
    return const CentersListState(loading: true);
  }

  /// Enseña solo los de ese estado, o todos.
  Future<void> show(CenterStatus? status) {
    state = CentersListState(status: status, text: state.text, loading: true);
    return _load(page: 0);
  }

  /// Busca ese texto, dentro del estado elegido.
  Future<void> search(String text) {
    state = CentersListState(status: state.status, text: text, loading: true);
    return _load(page: 0);
  }

  /// Vuelve a pedir la lista desde el principio, con el mismo filtro.
  Future<void> reload() {
    state = CentersListState(
      status: state.status,
      text: state.text,
      loading: true,
    );
    return _load(page: 0);
  }

  /// Pide el tramo siguiente, con altas más antiguas.
  Future<void> more() {
    if (state.loading || !state.hasMore) {
      return Future.value();
    }
    state = CentersListState(
      status: state.status,
      text: state.text,
      rows: state.rows,
      hasMore: true,
      loading: true,
    );
    return _load(page: _page + 1);
  }

  /// Da de alta un centro y vuelve a pedir la lista, que ahora lo trae. Lanza un
  /// `CentersFailure` si no se puede.
  Future<void> create(NewCenter center) async {
    await ref.read(centersGatewayProvider).create(center);
    if (ref.mounted) {
      await reload();
    }
  }

  Future<void> _load({required int page}) async {
    final request = ++_requests;
    final earlier = page == 0 ? const <CenterRow>[] : state.rows;
    try {
      final found = await ref
          .read(centersGatewayProvider)
          .search(status: state.status, text: state.text, page: page);
      // Si mientras tanto se ha pedido otra cosa, esta respuesta ya no interesa.
      if (ref.mounted && request == _requests) {
        _page = page;
        state = CentersListState(
          status: state.status,
          text: state.text,
          rows: [...earlier, ...found.rows],
          hasMore: found.hasMore,
        );
      }
    } on CentersFailure catch (failure) {
      if (ref.mounted && request == _requests) {
        state = CentersListState(
          status: state.status,
          text: state.text,
          rows: earlier,
          hasMore: page > 0,
          failure: failure,
        );
      }
    }
  }
}
