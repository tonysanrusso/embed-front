import 'package:embed_shared/api/api_failure.dart';

import '../domain/model/offering_failure.dart';

// Códigos de error del back (tabla de backoffice-api.yaml) que el panel distingue.
const _reasons = {
  'ERR-CAT-409': OfferingFailureReason.nameTaken,
  'ERR-CAT-4224': OfferingFailureReason.invalid,
  'ERR-CAT-4225': OfferingFailureReason.invalid,
  'ERR-CORE-400': OfferingFailureReason.invalid,
};

/// Ejecuta una llamada y traduce su fallo a un [OfferingFailure].
Future<T> guardOffering<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on ApiUnreachable {
    throw const OfferingFailure(OfferingFailureReason.unreachable);
  } on ApiRejection catch (rejection) {
    throw OfferingFailure(
      _reasons[rejection.code] ?? OfferingFailureReason.unexpected,
    );
  } on ApiFailure {
    throw const OfferingFailure(OfferingFailureReason.unexpected);
  }
}
