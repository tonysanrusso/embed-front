import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;
import 'package:embed_shared/api/api_failure.dart';

import '../domain/model/center_status.dart';
import '../domain/model/centers_failure.dart';

// Lo que comparten los adaptadores de los centros: cómo se traduce lo del contrato.

// Códigos de error del back (tabla de backoffice-api.yaml) que el panel distingue.
const _reasons = {
  'ERR-STF-409': CentersFailureReason.emailTaken,
  'ERR-STF-404': CentersFailureReason.administratorGone,
  'ERR-STF-4092': CentersFailureReason.invitationAccepted,
  'ERR-CTR-422': CentersFailureReason.countryUnknown,
  'ERR-CTR-404': CentersFailureReason.centerGone,
  'ERR-CTR-4231': CentersFailureReason.nameMismatch,
  'ERR-CORE-400': CentersFailureReason.invalid,
  'ERR-CORE-403': CentersFailureReason.forbidden,
};

dto.CenterStatus statusDto(CenterStatus status) => switch (status) {
  CenterStatus.trial => dto.CenterStatus.TRIAL,
  CenterStatus.active => dto.CenterStatus.ACTIVE,
  CenterStatus.suspended => dto.CenterStatus.SUSPENDED,
  CenterStatus.blocked => dto.CenterStatus.BLOCKED,
};

CenterStatus statusOf(dto.CenterStatus status) => switch (status) {
  dto.CenterStatus.TRIAL => CenterStatus.trial,
  dto.CenterStatus.ACTIVE => CenterStatus.active,
  dto.CenterStatus.SUSPENDED => CenterStatus.suspended,
  dto.CenterStatus.BLOCKED => CenterStatus.blocked,
};

/// Un día del contrato (`AAAA-MM-DD`), sin hora.
DateTime? dayOf(String? date) => date == null ? null : DateTime.parse(date);

/// Un día, como lo quiere el contrato; `null` si no hay.
String? dateText(DateTime? day) => day == null
    ? null
    : '${day.year.toString().padLeft(4, '0')}-'
          '${day.month.toString().padLeft(2, '0')}-'
          '${day.day.toString().padLeft(2, '0')}';

/// Un texto opcional: sin espacios de más, y sin enviar si queda vacío.
String? optionalText(String text) => text.trim().isEmpty ? null : text.trim();

/// Ejecuta una llamada y traduce su fallo a un [CentersFailure].
Future<T> guardCenters<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on ApiUnreachable {
    throw const CentersFailure(CentersFailureReason.unreachable);
  } on ApiRejection catch (rejection) {
    throw CentersFailure(
      _reasons[rejection.code] ?? CentersFailureReason.unexpected,
    );
  } on ApiFailure {
    throw const CentersFailure(CentersFailureReason.unexpected);
  }
}
