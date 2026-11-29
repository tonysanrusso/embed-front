import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/offered.dart';
import '../domain/model/reference_code.dart';

/// Lleva una lista de algo que la plataforma ofrece a los centros: la carga, da de alta,
/// cambia y reordena. [T] es cada cosa de la lista y [D] lo que se dice de ella. Los
/// cambios lanzan `OfferingFailure` y dejan la lista como está en el servidor.
abstract class OfferedController<T extends Offered, D>
    extends AsyncNotifier<List<T>> {
  /// Lo que hay en el servidor, en su orden.
  Future<List<T>> load();

  /// Guarda eso con ese código; con [order], además lo coloca ahí.
  Future<void> store(String code, D data, {int? order});

  D dataOf(T item);

  /// De dónde sale el código de uno nuevo.
  String nameOf(D data);

  @override
  Future<List<T>> build() => load();

  /// Da de alta uno nuevo, que queda el último.
  Future<void> create(D data) async {
    final codes = (state.value ?? const []).map((item) => item.code);
    await store(referenceCodeFor(nameOf(data), codes), data);
    await _refresh();
  }

  Future<void> change(String code, D data) async {
    await store(code, data);
    await _refresh();
  }

  /// Lo sube o lo baja un puesto.
  Future<void> move(String code, {required bool up}) async {
    final items = [...?state.value];
    final from = items.indexWhere((item) => item.code == code);
    final to = up ? from - 1 : from + 1;
    if (from < 0 || to < 0 || to >= items.length) {
      return;
    }
    items.insert(to, items.removeAt(from));
    try {
      for (final MapEntry(key: code, value: order) in ordersFor(
        items,
      ).entries) {
        final item = items.firstWhere((item) => item.code == code);
        await store(code, dataOf(item), order: order);
      }
    } finally {
      // Salga bien o a medias, la lista que vale es la del servidor.
      await _refresh();
    }
  }

  Future<void> _refresh() async {
    final items = await load();
    if (ref.mounted) {
      state = AsyncData(items);
    }
  }
}
