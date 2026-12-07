import 'dart:math' as math;

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/catalog.dart';
import '../domain/model/center_resources.dart';
import '../domain/model/list_order.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/catalog_gateway.dart';
import 'settings_guard.dart';

/// El catálogo, contra la API de la app.
class CatalogApiGateway implements CatalogGateway {
  const CatalogApiGateway(this._client);

  final ApiClient _client;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-CAT-4221': SettingsFailureReason.invalid,
    'ERR-CAT-4222': SettingsFailureReason.invalid,
    'ERR-CAT-409': SettingsFailureReason.catalogNameTaken,
    'ERR-CAT-4226': SettingsFailureReason.categoryInUse,
  };

  @override
  Future<Catalog> catalog() => guardSettings(() async {
    final categories = await _allCategories();
    final services = await _client.send(
      (api) => api.getAppCatalogApi().listServices(),
    );
    final products = await _client.send(
      (api) => api.getAppCatalogApi().listProducts(),
    );
    final professionals = await _client.send(
      (api) => api.getAppEmployeesApi().listProfessionals(),
    );
    final levels = await _client.send(
      (api) => api.getAppEmployeesApi().listEmployeeLevels(active: true),
    );
    final rooms = await _client.send(
      (api) => api.getAppResourcesApi().listRooms(active: true),
    );
    final equipment = await _client.send(
      (api) => api.getAppResourcesApi().listEquipment(active: true),
    );
    final taxes = await _client.send(
      (api) => api.getAppCatalogApi().listTaxTypes(),
    );
    return Catalog(
      taxes: [
        for (final tax in taxes)
          TaxOption(id: tax.id, name: tax.name, preferred: tax.preferred),
      ],
      categories: [
        for (final category in categories)
          if (category.active) _toCategory(category),
      ],
      services: [
        for (final service in services)
          ServiceRow(
            id: service.id,
            categoryId: service.categoryId,
            name: service.name,
            price: service.basePrice.toDouble(),
            durationMinutes: service.durationMinutes,
            phased: service.phased,
            active: service.active,
          ),
      ],
      products: [for (final product in products) _product(product)],
      professionals: [
        for (final professional in professionals)
          CatalogProfessional(id: professional.id, name: professional.fullName),
      ],
      levels: [
        for (final level in levels)
          CatalogLevel(id: level.id, name: level.name),
      ],
      resources: CenterResources(
        rooms: [
          for (final room in rooms)
            CenterResource(
              id: room.id,
              kind: ResourceKind.room,
              name: room.name,
            ),
        ],
        equipment: [
          for (final item in equipment)
            CenterResource(
              id: item.id,
              kind: ResourceKind.equipment,
              name: item.name,
            ),
        ],
      ),
    );
  });

  @override
  Future<ServiceSheet> service(String id) => guardSettings(
    () async => _sheet(
      await _client.send((api) => api.getAppCatalogApi().getService(id: id)),
    ),
  );

  @override
  Future<ServiceSheet> addService(ServiceBasics basics) =>
      guardSettings(() async {
        final created = await _client.send(
          (api) => api.getAppCatalogApi().createService(
            serviceRequest: dto.ServiceRequest(
              categoryId: basics.categoryId!,
              name: basics.name,
              basePrice: basics.price!,
              taxTypeId: basics.taxId,
              durationMinutes: basics.durationMinutes,
              internalDescription: basics.note,
              professionalIds: basics.professionalIds,
              active: basics.active,
            ),
          ),
        );
        return _sheet(created);
      }, reasons: _reasons);

  @override
  Future<ServiceSheet> saveService(String id, ServiceBasics basics) =>
      _resend(id, (now) => _request(now, basics: basics));

  @override
  Future<ServiceSheet> saveVariants(
    String id,
    List<ServiceVariant> variants,
  ) => _resend(id, (now) {
    final byId = {
      for (final variant in now.variants)
        if (variant.id != null) variant.id!: variant,
    };
    // Una variante quitada conserva su nombre: añadirla otra vez es volver a usarla.
    dto.ServiceVariant? retired(String name) => now.variants
        .where((variant) => !(variant.active ?? true))
        .where((variant) => variant.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    return _request(
      now,
      variants: [
        for (final variant in variants)
          () {
            final old = byId[variant.id] ?? retired(variant.name);
            return dto.ServiceVariant(
              id: old?.id,
              name: variant.name,
              // Si va por fases, lo que dura es lo que suman: no se indica.
              durationMinutes: variant.phased ? null : variant.durationMinutes,
              basePrice: variant.price,
              active: true,
              phases: _phaseDtos(variant.phases),
              // Su precio por nivel es el que se indica; la duración propia de un
              // nivel, que aquí no se toca, se conserva.
              levelPrices: [
                for (final entry in variant.levelPrices.entries)
                  dto.LevelPrice(
                    levelId: entry.key,
                    price: entry.value,
                    durationMinutes: old?.levelPrices
                        ?.where((price) => price.levelId == entry.key)
                        .firstOrNull
                        ?.durationMinutes,
                  ),
              ],
              professionalPrices: old?.professionalPrices,
            );
          }(),
        // Las que no vienen las desactiva el servidor.
      ],
    );
  });

  @override
  Future<ServiceSheet> savePrices(
    String id, {
    required Map<String, double> levelPrices,
    required Map<String, double> professionalPrices,
  }) => _resend(id, (now) {
    // La duración propia de un nivel o de una persona no se toca aquí: se conserva.
    final levelMinutes = {
      for (final price in now.levelPrices) price.levelId: price.durationMinutes,
    };
    final personMinutes = {
      for (final price in now.professionalPrices)
        price.employeeId: price.durationMinutes,
    };
    return _request(
      now,
      levelPrices: [
        for (final entry in levelPrices.entries)
          dto.LevelPrice(
            levelId: entry.key,
            price: entry.value,
            durationMinutes: levelMinutes[entry.key],
          ),
      ],
      professionalPrices: [
        for (final entry in professionalPrices.entries)
          dto.ProfessionalPrice(
            employeeId: entry.key,
            price: entry.value,
            durationMinutes: personMinutes[entry.key],
          ),
      ],
    );
  });

  @override
  Future<void> moveService(String id, int step) => guardSettings(() async {
    final all = await _client.send(
      (api) => api.getAppCatalogApi().listServices(),
    );
    final categoryId = all.firstWhere((one) => one.id == id).categoryId;
    // Como llegan es como se ven: los que se ofrecen de su categoría.
    final offered = [
      for (final one in all)
        if (one.active && one.categoryId == categoryId) one,
    ];
    final next = moved(
      offered,
      offered.indexWhere((one) => one.id == id),
      step,
    );
    // Cada uno a su puesto: un servicio se guarda entero, así que se lee antes, y solo
    // se guardan los que cambian.
    for (final (index, one) in next.indexed) {
      final now = await _client.send(
        (api) => api.getAppCatalogApi().getService(id: one.id),
      );
      if (now.sortOrder != index + 1) {
        await _client.send(
          (api) => api.getAppCatalogApi().updateService(
            id: one.id,
            serviceRequest: _request(now, sortOrder: index + 1),
          ),
        );
      }
    }
  }, reasons: _reasons);

  @override
  Future<void> moveProduct(String id, int step) => guardSettings(() async {
    final all = await _client.send(
      (api) => api.getAppCatalogApi().listProducts(),
    );
    final categoryId = all.firstWhere((one) => one.id == id).categoryId;
    final sold = [
      for (final one in all)
        if (one.active && one.categoryId == categoryId) one,
    ];
    final next = moved(sold, sold.indexWhere((one) => one.id == id), step);
    for (final (index, one) in next.indexed) {
      if (one.sortOrder != index + 1) {
        await _client.send(
          (api) => api.getAppCatalogApi().updateProduct(
            id: one.id,
            productRequest: dto.ProductRequest(
              categoryId: one.categoryId,
              name: one.name,
              price: one.price,
              taxTypeId: one.taxTypeId,
              sortOrder: index + 1,
              active: one.active,
            ),
          ),
        );
      }
    }
  }, reasons: _reasons);

  /// Un servicio se guarda entero: se lee como está, se cambia lo que toca y se reenvía.
  Future<ServiceSheet> _resend(
    String id,
    dto.ServiceRequest Function(dto.ServiceResponse now) change,
  ) => guardSettings(() async {
    final now = await _client.send(
      (api) => api.getAppCatalogApi().getService(id: id),
    );
    final saved = await _client.send(
      (api) => api.getAppCatalogApi().updateService(
        id: id,
        serviceRequest: change(now),
      ),
    );
    return _sheet(saved);
  }, reasons: _reasons);

  @override
  Future<ServiceSheet> saveTiming(String id, ServiceTiming timing) =>
      _resend(id, (now) => _request(now, timing: timing));

  @override
  Future<ServiceSheet> saveDeposit(String id, ServiceDeposit deposit) =>
      _resend(id, (now) => _request(now, deposit: deposit));

  @override
  Future<ServiceSheet> saveResources(
    String id, {
    required Set<String> roomIds,
    required Set<String> equipmentIds,
  }) => _resend(
    id,
    (now) => _request(now, roomIds: roomIds, equipmentIds: equipmentIds),
  );

  @override
  Future<ServiceSheet> saveRequirements(
    String id,
    ServiceRequirements requirements,
  ) => _resend(id, (now) => _request(now, requirements: requirements));

  static const _levels = {
    RegistrationLevel.walkIn: dto.RegistrationLevel.WALK_IN,
    RegistrationLevel.basic: dto.RegistrationLevel.BASIC,
    RegistrationLevel.full: dto.RegistrationLevel.FULL,
  };

  static const _photos = {
    PhotosPolicy.none: dto.PhotosPolicy.NONE,
    PhotosPolicy.recommended: dto.PhotosPolicy.RECOMMENDED,
    PhotosPolicy.required: dto.PhotosPolicy.REQUIRED,
  };

  static const _depositKinds = {
    DepositKind.none: dto.DepositType.NONE,
    DepositKind.fixed: dto.DepositType.FIXED,
    DepositKind.percent: dto.DepositType.PERCENT,
  };

  /// El servicio tal como está, con lo que se indique cambiado.
  static dto.ServiceRequest _request(
    dto.ServiceResponse now, {
    ServiceBasics? basics,
    List<dto.ServiceVariant>? variants,
    List<dto.LevelPrice>? levelPrices,
    List<dto.ProfessionalPrice>? professionalPrices,
    ServiceTiming? timing,
    ServiceDeposit? deposit,
    Set<String>? roomIds,
    Set<String>? equipmentIds,
    ServiceRequirements? requirements,
    int? sortOrder,
  }) {
    // Lo que pide, tal como queda guardado: con lo que arrastran el consentimiento y las
    // preguntas propias.
    final asked = requirements?.settled;
    final phases = timing == null ? now.phases : _phaseDtos(timing.phases);
    final phased = phases.isNotEmpty;
    var duration = basics == null
        ? now.durationMinutes
        : basics.durationMinutes;
    if (phased) {
      // Por fases, lo que dura es lo que suman: no lleva otra duración.
      duration = null;
    } else if (now.phases.isNotEmpty && duration == null) {
      // Deja de ir por fases: se queda durando lo que sumaban.
      duration = now.phases.fold<int>(
        0,
        (total, phase) => total + phase.durationMinutes,
      );
    }
    final levels = levelPrices ?? now.levelPrices;
    final people = professionalPrices ?? now.professionalPrices;
    return dto.ServiceRequest(
      categoryId: basics?.categoryId ?? now.categoryId,
      name: basics?.name ?? now.name,
      basePrice: basics?.price ?? now.basePrice,
      durationMinutes: duration,
      internalDescription: basics == null
          ? now.internalDescription
          : basics.note,
      professionalIds: basics?.professionalIds ?? now.professionalIds.toSet(),
      active: basics?.active ?? now.active,
      taxTypeId: basics?.taxId ?? now.taxTypeId,
      cleanupMinutes: timing?.cleanupMinutes ?? now.cleanupMinutes,
      cleanupOccupiesProfessional:
          timing?.cleanupBusy ?? now.cleanupOccupiesProfessional,
      depositType: deposit == null
          ? now.depositType
          : _depositKinds[deposit.kind],
      depositValue: deposit == null ? now.depositValue : deposit.value,
      registrationLevel: asked == null
          ? now.registrationLevel
          : _levels[asked.registration],
      requiresHealthQuestionnaire: asked == null
          ? now.requiresHealthQuestionnaire
          : asked.healthQuestionnaire,
      photosPolicy: asked == null ? now.photosPolicy : _photos[asked.photos],
      minDaysBetweenSessions: timing == null
          ? now.minDaysBetweenSessions
          : timing.minDaysBetween,
      consentTemplateId: asked == null
          ? now.consentTemplateId
          : asked.consentId,
      treatmentQuestionsTemplateId: asked == null
          ? now.treatmentQuestionsTemplateId
          : asked.questionsId,
      sessionNoteTemplateId: asked == null
          ? now.sessionNoteTemplateId
          : asked.notesId,
      sortOrder: sortOrder ?? now.sortOrder,
      phases: phases,
      variants: variants ?? now.variants,
      roomIds: roomIds ?? now.roomIds.toSet(),
      equipmentIds: equipmentIds ?? now.equipmentIds.toSet(),
      // Un servicio por fases no admite una duración propia de un nivel o de una persona.
      levelPrices: phased
          ? [
              for (final price in levels)
                dto.LevelPrice(levelId: price.levelId, price: price.price),
            ]
          : levels,
      professionalPrices: phased
          ? [
              for (final price in people)
                dto.ProfessionalPrice(
                  employeeId: price.employeeId,
                  price: price.price,
                ),
            ]
          : people,
    );
  }

  @override
  Future<ProductItem> addProduct(ProductData data) => guardSettings(
    () async => _product(
      await _client.send(
        (api) => api.getAppCatalogApi().createProduct(
          productRequest: dto.ProductRequest(
            categoryId: data.categoryId!,
            name: data.name,
            price: data.price!,
            taxTypeId: data.taxId,
            active: data.active,
          ),
        ),
      ),
    ),
    reasons: _reasons,
  );

  @override
  Future<ProductItem> saveProduct(String id, ProductData data) =>
      guardSettings(() async {
        // El orden no se toca aquí.
        final now = (await _client.send(
          (api) => api.getAppCatalogApi().listProducts(),
        )).firstWhere((product) => product.id == id);
        return _product(
          await _client.send(
            (api) => api.getAppCatalogApi().updateProduct(
              id: id,
              productRequest: dto.ProductRequest(
                categoryId: data.categoryId!,
                name: data.name,
                price: data.price!,
                taxTypeId: data.taxId ?? now.taxTypeId,
                sortOrder: now.sortOrder,
                active: data.active,
              ),
            ),
          ),
        );
      }, reasons: _reasons);

  @override
  Future<CatalogCategory> addCategory(
    CatalogKind kind,
    String name,
  ) => guardSettings(() async {
    final dtoKind = kind == CatalogKind.service
        ? dto.CategoryKind.SERVICE
        : dto.CategoryKind.PRODUCT;
    final all = (await _allCategories())
        .where((category) => category.kind == dtoKind)
        .toList();
    // Una categoría quitada conserva su nombre: añadirla otra vez es volver a usarla.
    final retired = all
        .where((category) => !category.active)
        .where((category) => category.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    if (retired != null) {
      return _toCategory(await _putCategory(retired, name: name, active: true));
    }
    final last = all.fold(
      0,
      (top, category) => math.max(top, category.sortOrder),
    );
    return _toCategory(
      await _client.send(
        (api) => api.getAppCatalogApi().createCategory(
          categoryCreateRequest: dto.CategoryCreateRequest(
            kind: dtoKind,
            name: name,
            sortOrder: math.min(last + 1, 999),
          ),
        ),
      ),
    );
  }, reasons: _reasons);

  @override
  Future<void> renameCategory(String id, String name) => guardSettings(
    () async => _putCategory(await _category(id), name: name, active: true),
    reasons: _reasons,
  );

  @override
  Future<void> removeCategory(String id) => guardSettings(() async {
    final category = await _category(id);
    await _putCategory(category, name: category.name, active: false);
  }, reasons: _reasons);

  Future<List<dto.CategoryResponse>> _allCategories() =>
      _client.send((api) => api.getAppCatalogApi().listCategories());

  Future<dto.CategoryResponse> _category(String id) async =>
      (await _allCategories()).firstWhere((category) => category.id == id);

  /// Una categoría se guarda entera: lo que no cambia se reenvía como está.
  Future<dto.CategoryResponse> _putCategory(
    dto.CategoryResponse category, {
    required String name,
    required bool active,
  }) => _client.send(
    (api) => api.getAppCatalogApi().updateCategory(
      id: category.id,
      categoryUpdateRequest: dto.CategoryUpdateRequest(
        name: name,
        sortOrder: category.sortOrder,
        active: active,
      ),
    ),
  );

  static CatalogCategory _toCategory(dto.CategoryResponse category) =>
      CatalogCategory(
        id: category.id,
        kind: category.kind == dto.CategoryKind.SERVICE
            ? CatalogKind.service
            : CatalogKind.product,
        name: category.name,
      );

  static ProductItem _product(dto.ProductResponse product) => ProductItem(
    id: product.id,
    data: ProductData(
      name: product.name,
      categoryId: product.categoryId,
      price: product.price.toDouble(),
      taxId: product.taxTypeId,
      active: product.active,
    ),
  );

  static ServiceSheet _sheet(dto.ServiceResponse service) => ServiceSheet(
    id: service.id,
    basics: ServiceBasics(
      name: service.name,
      categoryId: service.categoryId,
      price: service.basePrice.toDouble(),
      durationMinutes: service.durationMinutes,
      professionalIds: service.professionalIds.toSet(),
      note: service.internalDescription,
      taxId: service.taxTypeId,
      active: service.active,
    ),
    variants: [
      for (final variant in service.variants)
        if (variant.active ?? true)
          ServiceVariant(
            id: variant.id,
            name: variant.name,
            durationMinutes: variant.durationMinutes,
            price: variant.basePrice?.toDouble(),
            phases: _phasesOf(variant.phases ?? const []),
            levelPrices: {
              for (final price
                  in variant.levelPrices ?? const <dto.LevelPrice>[])
                price.levelId: price.price.toDouble(),
            },
          ),
    ],
    levelPrices: {
      for (final price in service.levelPrices)
        price.levelId: price.price.toDouble(),
    },
    professionalPrices: {
      for (final price in service.professionalPrices)
        price.employeeId: price.price.toDouble(),
    },
    roomIds: service.roomIds.toSet(),
    equipmentIds: service.equipmentIds.toSet(),
    requirements: ServiceRequirements(
      registration: _levels.entries
          .firstWhere((entry) => entry.value == service.registrationLevel)
          .key,
      healthQuestionnaire: service.requiresHealthQuestionnaire,
      photos: _photos.entries
          .firstWhere((entry) => entry.value == service.photosPolicy)
          .key,
      consentId: service.consentTemplateId,
      questionsId: service.treatmentQuestionsTemplateId,
      notesId: service.sessionNoteTemplateId,
    ),
    timing: ServiceTiming(
      phases: _phasesOf(service.phases),
      cleanupMinutes: service.cleanupMinutes,
      cleanupBusy: service.cleanupOccupiesProfessional,
      minDaysBetween: service.minDaysBetweenSessions,
    ),
    deposit: ServiceDeposit(
      kind: _depositKinds.entries
          .firstWhere((entry) => entry.value == service.depositType)
          .key,
      value: service.depositValue?.toDouble(),
    ),
  );
}

/// Las fases, del contrato a como las ve el formulario.
List<ServicePhase> _phasesOf(Iterable<dto.ServicePhase> phases) => [
  for (final phase in phases)
    ServicePhase(
      kind: phase.type == dto.PhaseType.WORK ? PhaseKind.work : PhaseKind.wait,
      minutes: phase.durationMinutes,
    ),
];

/// Las fases tal como las pide el contrato. Solo se llama con fases que valen.
List<dto.ServicePhase> _phaseDtos(List<ServicePhase> phases) => [
  for (final phase in phases)
    dto.ServicePhase(
      type: phase.kind == PhaseKind.work
          ? dto.PhaseType.WORK
          : dto.PhaseType.WAIT,
      durationMinutes: phase.minutes!,
    ),
];
