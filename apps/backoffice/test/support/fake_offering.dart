import 'package:embed_backoffice/features/offering/domain/model/center_type.dart';
import 'package:embed_backoffice/features/offering/domain/model/client_term.dart';
import 'package:embed_backoffice/features/offering/domain/model/offering_failure.dart';
import 'package:embed_backoffice/features/offering/domain/port/center_types_gateway.dart';
import 'package:embed_backoffice/features/offering/domain/port/client_terms_gateway.dart';

/// Lo que comparten los dos dobles: guardan por código como el servidor (crean si no
/// existe; sin orden, conserva su sitio o va el último) y sirven la lista por su orden.
class OfferedStore<D> {
  OfferedStore(Map<String, D> initial, this._nameOf) {
    for (final MapEntry(key: code, value: data) in initial.entries) {
      _data[code] = data;
      _order[code] = _order.length + 1;
    }
  }

  final String Function(D) _nameOf;
  final _data = <String, D>{};
  final _order = <String, int>{};

  /// Lo que falla al cargar, y lo que falla cada guardado a partir del que se diga.
  OfferingFailure? listFailure;
  OfferingFailure? saveFailure;
  int savesBeforeFailure = 0;

  /// Lo guardado, en orden: el código y, si se colocó, dónde.
  final saves = <(String, int?)>[];

  List<(String, int, D)> list() {
    final failure = listFailure;
    if (failure != null) {
      throw failure;
    }
    final codes = _data.keys.toList()
      ..sort((a, b) => _order[a]!.compareTo(_order[b]!));
    return [for (final code in codes) (code, _order[code]!, _data[code] as D)];
  }

  void save(String code, D data, int? order) {
    final failure = saveFailure;
    if (failure != null && saves.length >= savesBeforeFailure) {
      throw failure;
    }
    final name = _nameOf(data).toLowerCase();
    if (_data.entries.any(
      (other) =>
          other.key != code && _nameOf(other.value).toLowerCase() == name,
    )) {
      throw const OfferingFailure(OfferingFailureReason.nameTaken);
    }
    saves.add((code, order));
    _data[code] = data;
    _order[code] =
        order ??
        _order[code] ??
        (_order.values.fold(0, (a, b) => a > b ? a : b) + 1);
  }
}

/// Los tipos de centro, en memoria.
class FakeCenterTypesGateway implements CenterTypesGateway {
  FakeCenterTypesGateway(Map<String, CenterTypeData> types)
    : store = OfferedStore(types, (data) => data.name.trim());

  final OfferedStore<CenterTypeData> store;

  CenterTypeData of(String code) => store._data[code]!;

  List<String> get codes => [for (final (code, _, _) in store.list()) code];

  @override
  Future<List<CenterType>> list() async => [
    for (final (code, order, data) in store.list())
      CenterType(code: code, order: order, data: data),
  ];

  @override
  Future<void> save(String code, CenterTypeData data, {int? order}) async =>
      store.save(code, data, order);
}

/// Los términos, en memoria.
class FakeClientTermsGateway implements ClientTermsGateway {
  FakeClientTermsGateway(Map<String, ClientTermData> terms)
    : store = OfferedStore(terms, (data) => data.singular);

  final OfferedStore<ClientTermData> store;

  ClientTermData of(String code) => store._data[code]!;

  List<String> get codes => [for (final (code, _, _) in store.list()) code];

  @override
  Future<List<ClientTerm>> list() async => [
    for (final (code, order, data) in store.list())
      ClientTerm(code: code, order: order, data: data),
  ];

  @override
  Future<void> save(String code, ClientTermData data, {int? order}) async =>
      store.save(code, data, order);
}
