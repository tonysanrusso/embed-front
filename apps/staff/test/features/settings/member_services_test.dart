import 'package:embed_staff/features/settings/domain/model/catalog.dart';
import 'package:embed_staff/features/settings/domain/model/center_resources.dart';
import 'package:embed_staff/features/settings/domain/model/member_services.dart';
import 'package:flutter_test/flutter_test.dart';

ServiceRow _service(String id, String categoryId, {bool active = true}) =>
    ServiceRow(
      id: id,
      categoryId: categoryId,
      name: 'Servicio $id',
      price: 90,
      durationMinutes: 45,
      hasVariants: false,
      phased: false,
      active: active,
    );

void main() {
  test('se enseñan los servicios en uso, por categorías de servicios y en su orden', () {
    final services = MemberServices.of(
      Catalog(
        categories: const [
          CatalogCategory(
            id: 'c1',
            kind: CatalogKind.service,
            name: 'Faciales',
          ),
          CatalogCategory(id: 'c2', kind: CatalogKind.service, name: 'Vacía'),
          CatalogCategory(
            id: 'p1',
            kind: CatalogKind.product,
            name: 'Cosmética',
          ),
          CatalogCategory(id: 'c3', kind: CatalogKind.service, name: 'Láser'),
        ],
        services: [
          _service('s1', 'c1'),
          _service('s2', 'c3'),
          _service('s3', 'c1', active: false),
          _service('s4', 'c1'),
        ],
        products: const [],
        professionals: const [],
        levels: const [],
        resources: const CenterResources(rooms: [], equipment: []),
      ),
      {'s1', 's3'},
    );

    // Ni la categoría sin servicios en uso ni la de productos.
    expect(services.groups.map((group) => group.name), ['Faciales', 'Láser']);
    expect(services.groups.first.services.map((service) => service.id), [
      's1',
      's4',
    ]);
    // El que ya no se ofrece no se enseña, pero sigue marcado.
    expect(services.marked, {'s1', 's3'});
  });
}
