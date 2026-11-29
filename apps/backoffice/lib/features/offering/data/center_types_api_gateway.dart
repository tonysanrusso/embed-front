import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;

import '../../../core/api/panel_client.dart';
import '../domain/model/center_type.dart';
import '../domain/port/center_types_gateway.dart';
import 'offering_api_support.dart';

/// Los tipos de centro, contra la API del panel.
class CenterTypesApiGateway implements CenterTypesGateway {
  const CenterTypesApiGateway(this._client);

  final PanelClient _client;

  static dto.CenterModuleCode _moduleDto(OfferedModule module) =>
      switch (module) {
        OfferedModule.clinicalRecord => dto.CenterModuleCode.CLINICAL_RECORD,
        OfferedModule.clinicalPhotos => dto.CenterModuleCode.CLINICAL_PHOTOS,
      };

  /// La facturación gestionada se contrata, no se propone: un tipo nunca la lleva.
  static OfferedModule? _moduleOf(dto.CenterModuleCode module) =>
      switch (module) {
        dto.CenterModuleCode.CLINICAL_RECORD => OfferedModule.clinicalRecord,
        dto.CenterModuleCode.CLINICAL_PHOTOS => OfferedModule.clinicalPhotos,
        dto.CenterModuleCode.MANAGED_BILLING => null,
      };

  @override
  Future<List<CenterType>> list() => guardOffering(() async {
    final types = await _client.send(
      (api) => api.getBackofficeContentApi().listCenterTypes(),
    );
    return [
      for (final type in types)
        CenterType(
          code: type.code,
          order: type.sortOrder,
          data: CenterTypeData(
            name: type.name,
            modules: {for (final module in type.modules) ?_moduleOf(module)},
            active: type.active,
          ),
        ),
    ];
  });

  @override
  Future<void> save(String code, CenterTypeData data, {int? order}) =>
      guardOffering(
        () => _client.send(
          (api) => api.getBackofficeContentApi().saveCenterType(
            code: code,
            centerTypeRequest: dto.CenterTypeRequest(
              name: data.name.trim(),
              // Guardar sustituye la lista: va siempre entera.
              modules: [for (final module in data.modules) _moduleDto(module)],
              sortOrder: order,
              active: data.active,
            ),
          ),
        ),
      );
}
