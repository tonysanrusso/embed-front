/// Lo que impide guardar un catálogo base.
enum CatalogProblem {
  /// Un servicio o una categoría sin nombre.
  missingName,

  /// Un servicio sin duración, o con una que no va de 1 a 1440 minutos.
  badDuration,

  /// Dos servicios con el mismo nombre en la misma categoría.
  repeatedService,

  /// Dos categorías con el mismo nombre: al guardarlas serían una sola.
  repeatedCategory,
}

/// Un servicio típico, con cuánto suele durar. Sin precio: lo pone cada centro.
class CatalogService {
  const CatalogService({required this.name, required this.minutes});

  /// Lo más que puede durar: un día.
  static const maxMinutes = 1440;

  final String name;

  /// `null` si no se ha escrito, o si lo escrito no es un número.
  final int? minutes;

  /// Una fila que se ha dejado sin rellenar: no cuenta.
  bool get blank => name.trim().isEmpty && minutes == null;
}

/// Una categoría del catálogo, con sus servicios en el orden en que se proponen.
class CatalogCategory {
  const CatalogCategory({required this.name, required this.services});

  final String name;
  final List<CatalogService> services;
}

/// El catálogo base de un tipo de centro en un país: los servicios típicos que se le
/// proponen al centro que empieza, por categorías.
class BaseCatalog {
  const BaseCatalog({
    required this.centerType,
    required this.categories,
    this.active = true,
  });

  /// El tipo de centro al que pertenece, por su código.
  final String centerType;
  final List<CatalogCategory> categories;

  /// Se ofrece. Si no, los centros dejan de verlo en su puesta en marcha.
  final bool active;

  int get serviceCount =>
      categories.fold(0, (count, category) => count + category.services.length);

  /// Como se guarda: sin las filas en blanco, sin las categorías que se quedan sin
  /// servicios y sin espacios de más.
  BaseCatalog get cleaned => BaseCatalog(
    centerType: centerType,
    active: active,
    categories: [
      for (final category in categories)
        if (category.services.any((service) => !service.blank))
          CatalogCategory(
            name: category.name.trim(),
            services: [
              for (final service in category.services)
                if (!service.blank)
                  CatalogService(
                    name: service.name.trim(),
                    minutes: service.minutes,
                  ),
            ],
          ),
    ],
  );

  /// Lo que impide guardarlo; `null` si se puede.
  CatalogProblem? get problem {
    final catalog = cleaned;
    final categoryNames = <String>{};
    for (final category in catalog.categories) {
      if (category.name.isEmpty) {
        return CatalogProblem.missingName;
      }
      if (!categoryNames.add(category.name.toLowerCase())) {
        return CatalogProblem.repeatedCategory;
      }
      final serviceNames = <String>{};
      for (final service in category.services) {
        if (service.name.isEmpty) {
          return CatalogProblem.missingName;
        }
        final minutes = service.minutes;
        if (minutes == null ||
            minutes < 1 ||
            minutes > CatalogService.maxMinutes) {
          return CatalogProblem.badDuration;
        }
        if (!serviceNames.add(service.name.toLowerCase())) {
          return CatalogProblem.repeatedService;
        }
      }
    }
    return null;
  }
}
