import 'dart:convert';
import 'dart:typed_data';

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/branch_directory.dart';
import '../domain/model/branch_contact.dart';
import '../domain/model/business_data.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/business_gateway.dart';
import 'settings_guard.dart';

/// Los datos del negocio, contra la API del back.
class BusinessApiGateway implements BusinessGateway {
  const BusinessApiGateway(this._client, this._branches);

  // Lo que el servidor puede rechazar de lo que aquí se escribe o se elige.
  static const _reasons = {
    'ERR-CTR-4225': SettingsFailureReason.taxIdInvalid,
    'ERR-CTR-409': SettingsFailureReason.taxIdTaken,
    // La plataforma retiró uno de esos tipos de centro mientras se elegía.
    'ERR-CTR-4229': SettingsFailureReason.invalid,
    'ERR-CTR-4230': SettingsFailureReason.invalid,
    // El logo no es una imagen PNG o JPEG de hasta 2 MB.
    'ERR-CTR-4228': SettingsFailureReason.invalid,
  };

  /// El código con el que el servidor dice que el centro no tiene logo.
  static const _noLogo = 'ERR-CTR-4044';

  final ApiClient _client;
  final BranchDirectory _branches;

  @override
  Future<BusinessSheet> sheet() => guardSettings(() async {
    // Una detrás de otra: en paralelo, un fallo llegaría envuelto y sin traducir.
    final data = await _client.send(
      (api) => api.getAppOnboardingApi().getBusinessData(),
    );
    final options = await _client.send(
      (api) => api.getAppOnboardingApi().getBusinessDataOptions(),
    );
    return BusinessSheet(
      data: _data(data),
      taxRegimes: [
        for (final regime in options.taxRegimes)
          TaxRegime(code: regime.code, name: regime.name),
      ],
      taxIdName: options.taxIdName,
      taxIdDigitsOnly: options.taxIdDigitsOnly,
      centerTypes: [
        for (final type in options.centerTypes)
          CenterTypeOption(code: type.code, name: type.name),
      ],
      clientTerms: [
        for (final term in options.clientTerms)
          ClientTermOption(code: term.code, plural: term.plural),
      ],
    );
  });

  @override
  Future<BusinessData> save(BusinessData data) => guardSettings(() async {
    final saved = await _client.send(
      (api) => api.getAppOnboardingApi().updateBusinessData(
        businessData: dto.BusinessData(
          tradeName: data.tradeName,
          legalName: data.legalName,
          taxId: data.taxId,
          taxRegimeCode: data.taxRegimeCode,
          centerTypes: data.centerTypes,
          clientTerm: data.clientTerm,
        ),
      ),
    );
    return _data(saved);
  }, reasons: _reasons);

  @override
  Future<BranchContact> contact() => guardSettings(() async {
    final branch = await _branches.main();
    return _contact(
      await _client.send(
        (api) => api.getAppBranchesApi().getBranch(id: branch.id),
      ),
    );
  });

  @override
  Future<BranchContact> saveContact(BranchContact contact) =>
      guardSettings(() async {
        final branch = await _branches.main();
        // El nombre y la zona horaria de la sede no se tocan aquí: se envían como están.
        final current = await _client.send(
          (api) => api.getAppBranchesApi().getBranch(id: branch.id),
        );
        final saved = await _client.send(
          (api) => api.getAppBranchesApi().updateBranch(
            id: branch.id,
            branchUpdateRequest: dto.BranchUpdateRequest(
              name: current.name,
              timezone: current.timezone,
              address: contact.address,
              phone: contact.phone,
              whatsapp: contact.whatsapp,
            ),
          ),
        );
        return _contact(saved);
        // La pantalla ya no deja enviar un WhatsApp sin prefijo; si aun así el contrato lo
        // rechaza, es que los valores no valen.
      }, reasons: const {'ERR-CORE-400': SettingsFailureReason.invalid});

  static BranchContact _contact(dto.BranchResponse branch) => BranchContact(
    address: branch.address,
    phone: branch.phone,
    whatsapp: branch.whatsapp,
  );

  static BusinessData _data(dto.BusinessData data) => BusinessData(
    tradeName: data.tradeName,
    legalName: data.legalName,
    taxId: data.taxId,
    taxRegimeCode: data.taxRegimeCode,
    centerTypes: {...?data.centerTypes},
    // El servidor lo da siempre: cada centro tiene uno desde que nace.
    clientTerm: data.clientTerm!,
  );

  @override
  Future<Uint8List?> logo() => guardSettings(() async {
    try {
      return await _client.send((api) => api.getAppCenterApi().getCenterLogo());
    } on ApiRejection catch (rejection) {
      // No tener logo no es un fallo: es lo normal en un centro que empieza.
      if (rejection.code == _noLogo) {
        return null;
      }
      rethrow;
    }
  });

  @override
  Future<void> saveLogo(Uint8List image) => guardSettings(
    () => _client.send(
      (api) => api.getAppCenterApi().uploadCenterLogo(
        centerLogoRequest: dto.CenterLogoRequest(image: base64Encode(image)),
      ),
    ),
    reasons: _reasons,
  );

  @override
  Future<void> removeLogo() => guardSettings(
    () => _client.send((api) => api.getAppCenterApi().removeCenterLogo()),
  );
}
