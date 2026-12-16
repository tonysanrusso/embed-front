import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;

import '../../../core/api/panel_client.dart';
import '../domain/model/center_administrator.dart';
import '../domain/model/center_data.dart';
import '../domain/model/center_deletion_preview.dart';
import '../domain/model/center_detail.dart';
import '../domain/model/center_status.dart';
import '../domain/model/center_usage.dart';
import '../domain/port/center_gateway.dart';
import 'centers_api_support.dart';

/// Un centro por dentro, contra la API del panel.
class CenterApiGateway implements CenterGateway {
  const CenterApiGateway(this._client);

  final PanelClient _client;

  static dto.CenterModuleCode _moduleDto(CenterModule module) =>
      switch (module) {
        CenterModule.clinicalRecord => dto.CenterModuleCode.CLINICAL_RECORD,
        CenterModule.clinicalPhotos => dto.CenterModuleCode.CLINICAL_PHOTOS,
      };

  /// La facturación gestionada todavía no existe: el panel no la enseña.
  static CenterModule? _moduleOf(dto.CenterModuleCode module) =>
      switch (module) {
        dto.CenterModuleCode.CLINICAL_RECORD => CenterModule.clinicalRecord,
        dto.CenterModuleCode.CLINICAL_PHOTOS => CenterModule.clinicalPhotos,
        dto.CenterModuleCode.MANAGED_BILLING => null,
      };

  @override
  Future<CenterDetail> detail(String centerId) => guardCenters(() async {
    final center = await _client.send(
      (api) => api.getBackofficeCentersApi().getCenter(id: centerId),
    );
    return CenterDetail(
      id: center.id,
      tradeName: center.tradeName,
      status: statusOf(center.status),
      countryCode: center.countryCode,
      currency: center.currency,
      locale: center.locale,
      createdOn: center.createdAt.toLocal(),
      trialEndsOn: dayOf(center.trialEndsOn),
      paidUntil: dayOf(center.paidUntil),
      ownerName: center.ownerName,
      ownerEmail: center.ownerEmail,
      ownerPhone: center.ownerPhone,
      notes: center.internalNotes,
      legalName: center.legalName,
      taxId: center.taxId,
      centerTypes: center.centerTypes ?? const [],
      billingMode: switch (center.billingMode) {
        dto.BillingMode.EXTERNAL => BillingMode.external,
        dto.BillingMode.MANAGED => BillingMode.managed,
        dto.BillingMode.OWN_PROVIDER => BillingMode.ownProvider,
      },
      modules: {
        for (final module in center.modules)
          if (module.enabled) ?_moduleOf(module.module),
      },
    );
  });

  @override
  Future<void> update(String centerId, CenterData data) => guardCenters(
    () => _client.send(
      (api) => api.getBackofficeCentersApi().updateCenter(
        id: centerId,
        centerUpdateRequest: dto.CenterUpdateRequest(
          tradeName: data.tradeName.trim(),
          ownerName: data.ownerName.trim(),
          ownerEmail: data.ownerEmail.trim(),
          ownerPhone: optionalText(data.ownerPhone),
          trialEndsOn: dateText(data.trialEndsOn),
          paidUntil: dateText(data.paidUntil),
          internalNotes: optionalText(data.notes),
        ),
      ),
    ),
  );

  @override
  Future<void> changeStatus(String centerId, CenterStatus status) =>
      guardCenters(
        () => _client.send(
          (api) => api.getBackofficeCentersApi().changeCenterStatus(
            id: centerId,
            centerStatusChangeRequest: dto.CenterStatusChangeRequest(
              status: statusDto(status),
            ),
          ),
        ),
      );

  @override
  Future<void> setModule(
    String centerId,
    CenterModule module, {
    required bool enabled,
  }) => guardCenters(
    () => _client.send(
      (api) => api.getBackofficeCentersApi().updateCenterModules(
        id: centerId,
        centerModulesUpdateRequest: dto.CenterModulesUpdateRequest(
          modules: [
            dto.CenterModule(module: _moduleDto(module), enabled: enabled),
          ],
        ),
      ),
    ),
  );

  @override
  Future<CenterUsage> usage(String centerId) => guardCenters(() async {
    final usage = await _client.send(
      (api) => api.getBackofficeCenterUsageApi().getCenterUsage(id: centerId),
    );
    return CenterUsage(
      staff: usage.users,
      devices: usage.activeDevices,
      monthStart: DateTime.parse(usage.monthStart),
      appointments: usage.appointments,
      sales: usage.sales,
      salesAmount: usage.salesAmount.toDouble(),
      currency: usage.currency,
    );
  });

  @override
  Future<Map<String, String>> centerTypeNames() => guardCenters(() async {
    final types = await _client.send(
      (api) => api.getBackofficeContentApi().listCenterTypes(),
    );
    return {for (final type in types) type.code: type.name};
  });

  @override
  Future<List<CenterAdministrator>> administrators(String centerId) =>
      guardCenters(() async {
        final administrators = await _client.send(
          (api) => api
              .getBackofficeCenterAdministratorsApi()
              .listCenterAdministrators(id: centerId),
        );
        return [
          for (final administrator in administrators)
            CenterAdministrator(
              employeeId: administrator.employeeId,
              fullName: administrator.fullName,
              loginEmail: administrator.loginEmail,
              active: administrator.active,
              invitationPending: administrator.invitationPending,
              lastLoginAt: administrator.lastLoginAt?.toLocal(),
            ),
        ];
      });

  @override
  Future<void> reissueInvitation(String centerId, String loginEmail) =>
      guardCenters(
        () => _client.send(
          (api) => api
              .getBackofficeCenterAdministratorsApi()
              .reissueAdministratorInvitation(
                id: centerId,
                administratorInvitationRequest:
                    dto.AdministratorInvitationRequest(email: loginEmail),
              ),
        ),
      );

  @override
  Future<void> changeLoginEmail(
    String centerId,
    String employeeId,
    String email,
  ) => guardCenters(
    () => _client.send(
      (api) => api
          .getBackofficeCenterAdministratorsApi()
          .changeAdministratorLoginEmail(
            id: centerId,
            employeeId: employeeId,
            administratorLoginEmailRequest: dto.AdministratorLoginEmailRequest(
              email: email.trim(),
            ),
          ),
    ),
  );

  @override
  Future<CenterDeletionPreview> deletionPreview(String centerId) =>
      guardCenters(() async {
        final preview = await _client.send(
          (api) =>
              api.getBackofficeCentersApi().getCenterDeletion(id: centerId),
        );
        return CenterDeletionPreview(
          tradeName: preview.tradeName,
          clients: preview.clients,
          appointments: preview.appointments,
          sales: preview.sales,
          signedDocuments: preview.signedDocuments,
          photos: preview.photos,
          devices: preview.devices,
          lastFullExportAt: preview.lastFullExportAt?.toLocal(),
          accounts: [
            for (final account in preview.accounts)
              DeletionAccount(
                email: account.email,
                fullName: account.fullName,
                kept: account.kept,
              ),
          ],
        );
      });

  @override
  Future<void> delete(String centerId, String tradeName) => guardCenters(
    () => _client.send(
      (api) => api.getBackofficeCentersApi().deleteCenter(
        id: centerId,
        centerDeletionRequest: dto.CenterDeletionRequest(
          tradeName: tradeName.trim(),
        ),
      ),
    ),
  );
}
