import 'catalog.dart';

/// Los servicios que hace alguien del equipo, entre los que el centro ofrece.
class MemberServices {
  const MemberServices({required this.groups, required this.marked});

  /// Lo que se enseña en su ficha: los servicios que el centro ofrece, por categorías y
  /// en el orden del catálogo, y los que tiene marcados.
  factory MemberServices.of(Catalog catalog, Set<String> marked) =>
      MemberServices(
        groups: [
          for (final category in catalog.categoriesOf(CatalogKind.service))
            ServiceGroup(
              name: category.name,
              services: [
                for (final service in catalog.services)
                  if (service.active && service.categoryId == category.id)
                    service,
              ],
            ),
        ].where((group) => group.services.isNotEmpty).toList(),
        marked: marked,
      );

  /// Las categorías que tienen algún servicio en uso.
  final List<ServiceGroup> groups;

  /// Los que tiene marcados. Puede haber alguno que el centro ya no ofrece y que por eso
  /// no sale en [groups]: se conserva tal cual al guardar.
  final Set<String> marked;
}

/// Una categoría con sus servicios en uso.
class ServiceGroup {
  const ServiceGroup({required this.name, required this.services});

  final String name;
  final List<ServiceRow> services;
}
