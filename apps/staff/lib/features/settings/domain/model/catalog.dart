import 'center_resources.dart';

/// De qué es una categoría, o una lista del catálogo.
enum CatalogKind { service, product }

/// Una categoría en uso del catálogo.
class CatalogCategory {
  const CatalogCategory({
    required this.id,
    required this.kind,
    required this.name,
  });

  final String id;
  final CatalogKind kind;
  final String name;
}

/// Un servicio tal como sale en la lista.
class ServiceRow {
  const ServiceRow({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.price,
    required this.durationMinutes,
    required this.phased,
    required this.active,
  });

  final String id;
  final String categoryId;
  final String name;
  final double price;

  /// `null` si la ponen sus variantes o sus fases.
  final int? durationMinutes;

  /// Va por fases de trabajo y de espera.
  final bool phased;

  /// `false`: ya no se ofrece.
  final bool active;
}

/// Un impuesto de los que el país del centro ofrece para lo que vende: gravado, exonerado,
/// inafecto. Los fija la plataforma; el centro solo elige.
class TaxOption {
  const TaxOption({
    required this.id,
    required this.name,
    required this.preferred,
  });

  final String id;
  final String name;

  /// El que se pone si no se dice otro.
  final bool preferred;
}

/// Lo que se rellena de un producto de venta.
class ProductData {
  const ProductData({
    required this.name,
    required this.categoryId,
    required this.price,
    required this.active,
    this.taxId,
  });

  final String name;
  final String? categoryId;
  final double? price;

  /// Su impuesto; `null`: el que el servidor ponga, o el que ya tenía.
  final String? taxId;

  /// `false`: ya no se vende.
  final bool active;

  bool get valid => name.isNotEmpty && categoryId != null && price != null;

  ProductData withActive({required bool active}) => ProductData(
    name: name,
    categoryId: categoryId,
    price: price,
    taxId: taxId,
    active: active,
  );

  @override
  bool operator ==(Object other) =>
      other is ProductData &&
      other.name == name &&
      other.categoryId == categoryId &&
      other.price == price &&
      other.taxId == taxId &&
      other.active == active;

  @override
  int get hashCode => Object.hash(name, categoryId, price, taxId, active);
}

/// Un producto de venta.
class ProductItem {
  const ProductItem({required this.id, required this.data});

  final String id;
  final ProductData data;
}

/// Un nivel de profesional, para dar a un servicio otro precio según quién lo hace.
class CatalogLevel {
  const CatalogLevel({required this.id, required this.name});

  final String id;
  final String name;
}

/// Alguien que atiende, para decir quién hace cada servicio.
class CatalogProfessional {
  const CatalogProfessional({required this.id, required this.name});

  final String id;
  final String name;
}

/// El catálogo del centro: lo que se hace y lo que se vende, por categorías.
class Catalog {
  const Catalog({
    required this.categories,
    required this.services,
    required this.products,
    required this.professionals,
    required this.levels,
    required this.resources,
    this.taxes = const [],
  });

  /// Los impuestos entre los que se elige, en el orden de la plataforma. Con uno solo no
  /// hay nada que elegir.
  final List<TaxOption> taxes;

  /// El impuesto con el que nace lo nuevo: el que la plataforma marca, si hay donde elegir.
  String? get preferredTaxId =>
      taxes.where((tax) => tax.preferred).firstOrNull?.id;

  /// Las categorías en uso, de servicios y de productos, en su orden.
  final List<CatalogCategory> categories;

  /// Todos los servicios, los que se ofrecen y los que ya no.
  final List<ServiceRow> services;
  final List<ProductItem> products;

  /// Quienes atienden hoy en el centro.
  final List<CatalogProfessional> professionals;

  /// Los niveles de profesional en uso, del más básico al más alto.
  final List<CatalogLevel> levels;

  /// Los espacios y las máquinas en uso, entre los que elige cada servicio.
  final CenterResources resources;

  List<CatalogCategory> categoriesOf(CatalogKind kind) => [
    for (final category in categories)
      if (category.kind == kind) category,
  ];

  /// Los servicios de una categoría; [offered] dice si los que se ofrecen o los que no.
  List<ServiceRow> servicesIn(String categoryId, {required bool offered}) => [
    for (final service in services)
      if (service.categoryId == categoryId && service.active == offered)
        service,
  ];

  List<ProductItem> productsIn(String categoryId, {required bool offered}) => [
    for (final product in products)
      if (product.data.categoryId == categoryId &&
          product.data.active == offered)
        product,
  ];

  bool _hasCategory(String? id) =>
      categories.any((category) => category.id == id);

  /// Los servicios que ya no se ofrecen y cuya categoría, además, se quitó.
  List<ServiceRow> get strayServices => [
    for (final service in services)
      if (!service.active && !_hasCategory(service.categoryId)) service,
  ];

  /// Los productos que ya no se venden y cuya categoría, además, se quitó.
  List<ProductItem> get strayProducts => [
    for (final product in products)
      if (!product.data.active && !_hasCategory(product.data.categoryId))
        product,
  ];

  /// Cuántos de esa lista ya no se ofrecen.
  int retired(CatalogKind kind) => kind == CatalogKind.service
      ? services.where((service) => !service.active).length
      : products.where((product) => !product.data.active).length;

  /// Cuántos hay en esa lista, se ofrezcan o no.
  int total(CatalogKind kind) =>
      kind == CatalogKind.service ? services.length : products.length;

  /// Cuántos se ofrecen en una categoría. Mientras tenga alguno no se puede quitar.
  int offeredIn(CatalogCategory category) =>
      category.kind == CatalogKind.service
      ? servicesIn(category.id, offered: true).length
      : productsIn(category.id, offered: true).length;
}

/// A partir de cuántos servicios o productos se ofrece buscar entre ellos: menos caben a
/// la vista.
const catalogSearchFrom = 9;

/// Si un nombre contiene lo escrito, sin distinguir mayúsculas ni tildes. Sin nada
/// escrito, cualquiera vale.
bool catalogNameMatches(String name, String typed) =>
    _plain(name).contains(_plain(typed.trim()));

const _accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u'};

String _plain(String text) => text.toLowerCase().split('').map((letter) {
  return _accents[letter] ?? letter;
}).join();

/// Lo esencial de un servicio, que es lo que se rellena en su ficha.
class ServiceBasics {
  const ServiceBasics({
    required this.name,
    required this.categoryId,
    required this.price,
    required this.durationMinutes,
    required this.professionalIds,
    required this.active,
    this.note,
    this.taxId,
  });

  final String name;
  final String? categoryId;
  final double? price;
  final int? durationMinutes;

  /// Su impuesto; `null`: el que el servidor ponga, o el que ya tenía.
  final String? taxId;

  /// Quién lo hace: solo con ellas se puede reservar.
  final Set<String> professionalIds;

  /// Una nota para el equipo; la clienta no la ve.
  final String? note;

  /// `false`: ya no se ofrece.
  final bool active;

  /// [needsDuration]: la duración no la ponen ni sus variantes ni sus fases.
  bool valid({required bool needsDuration}) =>
      name.isNotEmpty &&
      categoryId != null &&
      price != null &&
      (durationMinutes == null
          ? !needsDuration
          : durationMinutes! >= 1 && durationMinutes! <= 1440);

  ServiceBasics withActive({required bool active}) => ServiceBasics(
    name: name,
    categoryId: categoryId,
    price: price,
    durationMinutes: durationMinutes,
    professionalIds: professionalIds,
    note: note,
    taxId: taxId,
    active: active,
  );

  @override
  bool operator ==(Object other) =>
      other is ServiceBasics &&
      other.name == name &&
      other.categoryId == categoryId &&
      other.price == price &&
      other.durationMinutes == durationMinutes &&
      other.professionalIds.length == professionalIds.length &&
      other.professionalIds.containsAll(professionalIds) &&
      other.note == note &&
      other.taxId == taxId &&
      other.active == active;

  @override
  int get hashCode => Object.hash(
    name,
    categoryId,
    price,
    durationMinutes,
    Object.hashAllUnordered(professionalIds),
    note,
    active,
  );
}

/// Una variante de un servicio: «Axilas», «Piernas completas». Lo que no dice, lo
/// hereda del servicio.
class ServiceVariant {
  const ServiceVariant({
    required this.name,
    this.id,
    this.durationMinutes,
    this.price,
    this.phases = const [],
    this.levelPrices = const {},
  });

  /// Vacío hasta que se guarda.
  final String? id;
  final String name;

  /// Lo que cuesta esta variante según el nivel de quien la hace, por nivel. El nivel que
  /// no está cuesta lo que la variante.
  final Map<String, double> levelPrices;

  /// Si falta, dura lo que el servicio.
  final int? durationMinutes;

  /// Si falta, cuesta lo que el servicio.
  final double? price;

  /// Sus fases propias, que sustituyen a las del servicio; vacía si no las lleva.
  final List<ServicePhase> phases;

  /// Va por fases propias: su duración es lo que suman, y no lleva otra.
  bool get phased => phases.isNotEmpty;

  bool get valid =>
      name.isNotEmpty &&
      ServicePhase.rowValid(phases) &&
      (durationMinutes == null ||
          (durationMinutes! >= 1 && durationMinutes! <= 1440));
}

/// Lo que pasa en una fase de un servicio: quien atiende trabaja, o espera a que algo
/// actúe y queda libre para otra clienta.
enum PhaseKind { work, wait }

/// Una fase de un servicio que va por fases.
class ServicePhase {
  const ServicePhase({required this.kind, required this.minutes});

  /// Cuántas fases como mucho, una detrás de otra.
  static const maxInARow = 20;

  final PhaseKind kind;
  final int? minutes;

  bool get valid => minutes != null && minutes! >= 1 && minutes! <= 1440;

  /// Lo que suman esas fases.
  static int totalOf(List<ServicePhase> phases) =>
      phases.fold(0, (total, phase) => total + (phase.minutes ?? 0));

  /// Si esas fases, en ese orden, valen: se empieza y se acaba trabajando. Ninguna
  /// también vale: es ir de un tirón.
  static bool rowValid(List<ServicePhase> phases) =>
      phases.isEmpty ||
      (phases.length <= maxInARow &&
          phases.every((phase) => phase.valid) &&
          phases.first.kind == PhaseKind.work &&
          phases.last.kind == PhaseKind.work);

  @override
  bool operator ==(Object other) =>
      other is ServicePhase && other.kind == kind && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(kind, minutes);
}

/// Cómo transcurre un servicio.
class ServiceTiming {
  const ServiceTiming({
    required this.phases,
    required this.cleanupMinutes,
    required this.cleanupBusy,
    required this.minDaysBetween,
  });

  /// Sus fases, en orden; vacía si va de un tirón.
  final List<ServicePhase> phases;

  /// Lo que se limpia o se prepara después: deja ocupados el espacio y la máquina.
  final int? cleanupMinutes;

  /// La limpieza ocupa también a quien atiende.
  final bool cleanupBusy;

  /// Los días que conviene dejar entre una sesión y la siguiente. Reservar antes solo
  /// avisa. Si falta, no se avisa de nada.
  final int? minDaysBetween;

  bool get phased => phases.isNotEmpty;

  /// Lo que suman sus fases.
  int get phasedMinutes => ServicePhase.totalOf(phases);

  bool get cleanupValid =>
      cleanupMinutes != null && cleanupMinutes! >= 0 && cleanupMinutes! <= 240;

  bool get minDaysValid =>
      minDaysBetween == null ||
      (minDaysBetween! >= 1 && minDaysBetween! <= 3650);

  /// Por fases, se empieza y se acaba trabajando.
  bool get valid =>
      ServicePhase.rowValid(phases) && cleanupValid && minDaysValid;

  @override
  bool operator ==(Object other) =>
      other is ServiceTiming &&
      other.cleanupMinutes == cleanupMinutes &&
      other.cleanupBusy == cleanupBusy &&
      other.minDaysBetween == minDaysBetween &&
      other.phases.length == phases.length &&
      Iterable<int>.generate(phases.length)
          .every((index) => other.phases[index] == phases[index]);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(phases),
    cleanupMinutes,
    cleanupBusy,
    minDaysBetween,
  );
}

/// Qué adelanto se pide al reservar un servicio.
enum DepositKind { none, fixed, percent }

/// El adelanto de un servicio.
class ServiceDeposit {
  const ServiceDeposit({required this.kind, this.value});

  static const none = ServiceDeposit(kind: DepositKind.none);

  final DepositKind kind;

  /// Un importe si es fijo, o un porcentaje del precio; nada si no se pide.
  final double? value;

  bool get valid => switch (kind) {
    DepositKind.none => value == null,
    DepositKind.fixed => value != null && value! > 0,
    DepositKind.percent => value != null && value! > 0 && value! <= 100,
  };

  @override
  bool operator ==(Object other) =>
      other is ServiceDeposit && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);
}

/// Qué hay que saber de la clienta para reservarle un servicio.
enum RegistrationLevel {
  /// Nada: basta con que llegue.
  walkIn,

  /// Nombre y teléfono.
  basic,

  /// Además, documento y fecha de nacimiento.
  full,
}

/// Si se hacen fotos de la sesión, de antes y de después.
enum PhotosPolicy { none, recommended, required }

/// Lo que un servicio pide a la clienta antes de empezar y lo que se apunta al terminar.
/// Por defecto no pide nada, como un corte de pelo.
class ServiceRequirements {
  const ServiceRequirements({
    this.registration = RegistrationLevel.walkIn,
    this.healthQuestionnaire = false,
    this.photos = PhotosPolicy.none,
    this.consentId,
    this.questionsId,
    this.notesId,
  });

  final RegistrationLevel registration;

  /// Pide el cuestionario de salud del centro.
  final bool healthQuestionnaire;
  final PhotosPolicy photos;

  /// El consentimiento que se firma en cada cita; `null` si no lleva.
  final String? consentId;

  /// Las preguntas propias del tratamiento, que se suman al cuestionario de salud.
  final String? questionsId;

  /// La plantilla de sus notas de sesión; `null` si la nota es un texto libre.
  final String? notesId;

  /// Con consentimiento el registro no se elige: tiene que ser completo.
  bool get registrationForced => consentId != null;

  RegistrationLevel get effectiveRegistration =>
      registrationForced ? RegistrationLevel.full : registration;

  /// Con preguntas propias se pide también el cuestionario de salud.
  bool get asksHealth => healthQuestionnaire || questionsId != null;

  ServiceRequirements _with({
    RegistrationLevel? registration,
    bool? healthQuestionnaire,
    PhotosPolicy? photos,
    required String? consentId,
    required String? questionsId,
    required String? notesId,
  }) => ServiceRequirements(
    registration: registration ?? this.registration,
    healthQuestionnaire: healthQuestionnaire ?? this.healthQuestionnaire,
    photos: photos ?? this.photos,
    consentId: consentId,
    questionsId: questionsId,
    notesId: notesId,
  );

  ServiceRequirements withRegistration(RegistrationLevel registration) => _with(
    registration: registration,
    consentId: consentId,
    questionsId: questionsId,
    notesId: notesId,
  );

  ServiceRequirements withConsent(String? id) =>
      _with(consentId: id, questionsId: questionsId, notesId: notesId);

  /// Pide o no el cuestionario de salud y, si lo pide, con qué preguntas propias.
  ServiceRequirements withHealth({required bool asked, String? questionsId}) =>
      _with(
        healthQuestionnaire: asked,
        consentId: consentId,
        questionsId: asked ? questionsId : null,
        notesId: notesId,
      );

  ServiceRequirements withPhotos(PhotosPolicy photos) => _with(
    photos: photos,
    consentId: consentId,
    questionsId: questionsId,
    notesId: notesId,
  );

  ServiceRequirements withNotes(String? id) =>
      _with(consentId: consentId, questionsId: questionsId, notesId: id);

  /// Como queda guardado: con lo que el consentimiento y las preguntas arrastran.
  ServiceRequirements get settled => _with(
    registration: effectiveRegistration,
    healthQuestionnaire: asksHealth,
    consentId: consentId,
    questionsId: questionsId,
    notesId: notesId,
  );

  @override
  bool operator ==(Object other) =>
      other is ServiceRequirements &&
      other.registration == registration &&
      other.healthQuestionnaire == healthQuestionnaire &&
      other.photos == photos &&
      other.consentId == consentId &&
      other.questionsId == questionsId &&
      other.notesId == notesId;

  @override
  int get hashCode => Object.hash(
    registration,
    healthQuestionnaire,
    photos,
    consentId,
    questionsId,
    notesId,
  );
}

/// La ficha de un servicio: lo esencial y lo que tiene de más.
class ServiceSheet {
  const ServiceSheet({
    required this.id,
    required this.basics,
    required this.variants,
    required this.timing,
    required this.deposit,
    required this.levelPrices,
    required this.professionalPrices,
    required this.roomIds,
    required this.equipmentIds,
    this.requirements = const ServiceRequirements(),
  });

  final String id;
  final ServiceBasics basics;

  /// Lo que pide a la clienta y lo que se apunta al terminar.
  final ServiceRequirements requirements;

  /// Sus variantes en uso; vacía si no tiene.
  final List<ServiceVariant> variants;

  /// Cómo transcurre: sus fases, la limpieza de después y los días entre sesiones.
  final ServiceTiming timing;

  /// Lo que se pide al reservarlo.
  final ServiceDeposit deposit;

  /// Lo que suman sus fases, si va por fases; entonces no tiene otra duración.
  int? get phasedMinutes => timing.phased ? timing.phasedMinutes : null;

  /// Otro precio para un nivel de profesional, por el identificador del nivel.
  final Map<String, double> levelPrices;

  /// Otro precio para una persona concreta, que manda sobre el de su nivel.
  final Map<String, double> professionalPrices;

  /// Dónde se puede hacer: en cualquiera de ellos que esté libre. Vacío si no ocupa
  /// espacio.
  final Set<String> roomIds;

  /// Qué máquinas necesita, todas a la vez.
  final Set<String> equipmentIds;

  List<String> get variantNames => [
    for (final variant in variants) variant.name,
  ];

  /// La duración hay que ponerla en el servicio: no la dan sus fases, y o no tiene
  /// variantes o a alguna le falta la suya.
  bool get needsDuration =>
      phasedMinutes == null &&
      (variants.isEmpty ||
          variants.any(
            (variant) => variant.durationMinutes == null && !variant.phased,
          ));
}
