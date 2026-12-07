import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/offered.dart';
import '../domain/model/reference_code.dart';
import '../domain/port/offered_gateway.dart';

/// Lleva una lista de algo que la plataforma ofrece a los centros: la carga, da de alta,
/// cambia y reordena. [T] es cada cosa de la lista y [D] lo que se dice de ella. Los
/// cambios lanzan `OfferingFailure` y dejan la lista como está en el servidor.
abstract class OfferedController<T extends Offered, D>
    extends AsyncNotifier<List<T>> {
  /// De dónde se lee y dónde se guarda. Cada operación lo pide una sola vez, antes de
  /// esperar a nada: si quien miraba se va a mitad, lo empezado se acaba igual.
  OfferedGateway<T, D> gateway();

  D dataOf(T item);

  /// De dónde sale el código de uno nuevo.
  String nameOf(D data);

  @override
  Future<List<T>> build() => gateway().list();

  /// Da de alta uno nuevo, que queda el último.
  Future<void> create(D data) async {
    final gateway = this.gateway();
    final codes = (state.value ?? const []).map((item) => item.code);
    await gateway.save(referenceCodeFor(nameOf(data), codes), data);
    await _refresh(gateway);
  }

  Future<void> change(String code, D data) async {
    final gateway = this.gateway();
    await gateway.save(code, data);
    await _refresh(gateway);
  }

  /// Lo sube o lo baja un puesto.
  Future<void> move(String code, {required bool up}) async {
    final gateway = this.gateway();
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
        await gateway.save(code, dataOf(item), order: order);
      }
    } finally {
      // Salga bien o a medias, la lista que vale es la del servidor.
      await _refresh(gateway);
    }
  }

  /// Vuelve a leer la lista. Lo guardado ya está hecho: si la lista no llega, el fallo es
  /// de ella (que lo enseña con su «Reintentar») y no de quien acaba de guardar, que al
  /// repetirlo lo haría dos veces.
  Future<void> _refresh(OfferedGateway<T, D> gateway) async {
    final items = await AsyncValue.guard(gateway.list);
    if (ref.mounted) {
      state = items;
    }
  }
}
