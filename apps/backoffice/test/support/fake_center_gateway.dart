import 'package:embed_backoffice/features/centers/domain/model/center_administrator.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_data.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_deletion_preview.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_detail.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_row.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_status.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_usage.dart';
import 'package:embed_backoffice/features/centers/domain/model/centers_failure.dart';
import 'package:embed_backoffice/features/centers/domain/port/center_gateway.dart';

import 'fake_centers_gateway.dart';

/// Un centro por dentro, en memoria: guarda lo que se le cambia, como el servidor, y lo
/// deja también en la lista de la que se viene.
class FakeCenterGateway implements CenterGateway {
  FakeCenterGateway({
    required this.center,
    required this.people,
    required this.usageNow,
    this.list,
    this.typeNames = const {
      'AESTHETIC': 'Estética',
      'MEDICAL_AESTHETIC': 'Medicina estética',
    },
    this.takenEmails = const {},
    this.deletion = const CenterDeletionPreview(
      tradeName: 'Estética Lumière',
      clients: 212,
      appointments: 1480,
      sales: 963,
      signedDocuments: 57,
      photos: 34,
      devices: 1,
      accounts: [],
    ),
  });

  CenterDetail center;
  List<CenterAdministrator> people;
  final FakeCentersGateway? list;
  final CenterUsage usageNow;
  final Map<String, String> typeNames;

  /// Correos con los que ya entra quien administra otro centro.
  final Set<String> takenEmails;

  /// Lo que falla al pedir el centro, y lo que falla cualquier cambio, mientras estén puestos.
  CentersFailure? detailFailure;
  CentersFailure? changeFailure;

  /// A qué correos se ha reenviado la invitación.
  final reissued = <String>[];

  /// Lo que se borraría al eliminarlo, y lo que falla al pedirlo y al eliminar.
  final CenterDeletionPreview deletion;
  CentersFailure? previewFailure;
  CentersFailure? deleteFailure;

  /// El centro se ha eliminado.
  bool deleted = false;

  void _failIfAsked() {
    final failure = changeFailure;
    if (failure != null) {
      throw failure;
    }
  }

  void _replace({
    CenterData? data,
    CenterStatus? status,
    Set<CenterModule>? modules,
  }) {
    final before = center;
    center = CenterDetail(
      id: before.id,
      tradeName: data?.tradeName.trim() ?? before.tradeName,
      status: status ?? before.status,
      countryCode: before.countryCode,
      currency: before.currency,
      locale: before.locale,
      createdOn: before.createdOn,
      trialEndsOn: data == null ? before.trialEndsOn : data.trialEndsOn,
      paidUntil: data == null ? before.paidUntil : data.paidUntil,
      ownerName: data?.ownerName.trim() ?? before.ownerName,
      ownerEmail: data?.ownerEmail.trim() ?? before.ownerEmail,
      ownerPhone: data == null
          ? before.ownerPhone
          : data.ownerPhone.trim().isEmpty
          ? null
          : data.ownerPhone.trim(),
      notes: data == null
          ? before.notes
          : data.notes.trim().isEmpty
          ? null
          : data.notes.trim(),
      legalName: before.legalName,
      taxId: before.taxId,
      centerTypes: before.centerTypes,
      billingMode: before.billingMode,
      modules: modules ?? before.modules,
    );
    final rows = list?.rows;
    final at = rows?.indexWhere((row) => row.id == center.id) ?? -1;
    if (rows != null && at >= 0) {
      rows[at] = CenterRow(
        id: center.id,
        tradeName: center.tradeName,
        status: center.status,
        ownerName: center.ownerName,
        ownerEmail: center.ownerEmail,
        trialEndsOn: center.trialEndsOn,
        paidUntil: center.paidUntil,
      );
    }
  }

  @override
  Future<CenterDetail> detail(String centerId) async {
    final failure = detailFailure;
    if (failure != null) {
      throw failure;
    }
    return center;
  }

  @override
  Future<void> update(String centerId, CenterData data) async {
    _failIfAsked();
    _replace(data: data);
  }

  @override
  Future<void> changeStatus(String centerId, CenterStatus status) async {
    _failIfAsked();
    _replace(status: status);
  }

  @override
  Future<void> setModule(
    String centerId,
    CenterModule module, {
    required bool enabled,
  }) async {
    _failIfAsked();
    _replace(
      modules: enabled
          ? {...center.modules, module}
          : center.modules.difference({module}),
    );
  }

  @override
  Future<CenterUsage> usage(String centerId) async => usageNow;

  @override
  Future<Map<String, String>> centerTypeNames() async => typeNames;

  @override
  Future<List<CenterAdministrator>> administrators(String centerId) async =>
      people;

  @override
  Future<void> reissueInvitation(String centerId, String loginEmail) async {
    _failIfAsked();
    reissued.add(loginEmail);
  }

  @override
  Future<void> changeLoginEmail(
    String centerId,
    String employeeId,
    String email,
  ) async {
    _failIfAsked();
    if (takenEmails.contains(email)) {
      throw const CentersFailure(CentersFailureReason.emailTaken);
    }
    people = [
      for (final person in people)
        person.employeeId == employeeId
            ? CenterAdministrator(
                employeeId: person.employeeId,
                fullName: person.fullName,
                loginEmail: email,
                active: person.active,
                invitationPending: true,
                lastLoginAt: person.lastLoginAt,
              )
            : person,
    ];
  }

  @override
  Future<CenterDeletionPreview> deletionPreview(String centerId) async {
    final failure = previewFailure;
    if (failure != null) {
      throw failure;
    }
    return deletion;
  }

  @override
  Future<void> delete(String centerId, String tradeName) async {
    final failure = deleteFailure;
    if (failure != null) {
      // Como el servidor: lo primero que hace es bloquearlo, y así se queda si falla.
      if (failure.reason == CentersFailureReason.unexpected) {
        _replace(status: CenterStatus.blocked);
      }
      throw failure;
    }
    if (!deletion.confirmedBy(tradeName)) {
      throw const CentersFailure(CentersFailureReason.nameMismatch);
    }
    deleted = true;
    list?.rows.removeWhere((row) => row.id == centerId);
  }
}
