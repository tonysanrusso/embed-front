import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/client_credit.dart';
import '../domain/model/client_attendance.dart';
import '../domain/model/client_visits.dart';
import '../domain/model/client_authorization.dart';
import '../domain/model/client_document_type.dart';
import '../domain/model/client_list_item.dart';
import '../domain/model/client_profile.dart';
import '../domain/model/client_tag.dart';
import '../domain/model/clinical_record.dart';
import '../domain/port/clients_gateway.dart';

// Puerto de las clientas. Quién lo implementa se decide en la raíz de composición
// (lib/app/composition.dart), y los tests ponen su doble.

final clientsGatewayProvider = Provider<ClientsGateway>(
  (ref) =>
      throw UnimplementedError('clientsGatewayProvider sin implementación'),
);

/// Los datos de una ficha, mientras está abierta.
final clientProfileProvider = FutureProvider.autoDispose
    .family<ClientProfile, String>(
      (ref, clientId) => ref.watch(clientsGatewayProvider).profile(clientId),
    );

/// Las faltas de una clienta, mientras su ficha está abierta.
final clientAttendanceProvider = FutureProvider.autoDispose
    .family<ClientAttendance, String>(
      (ref, clientId) => ref.watch(clientsGatewayProvider).attendance(clientId),
    );

/// Lo que una clienta ha autorizado, mientras su ficha está abierta.
/// Las citas de una ficha, con tantas de su historial como se pidan.
final clientVisitsProvider = FutureProvider.autoDispose
    .family<ClientVisits, ({String clientId, int historyLimit})>(
      (ref, wanted) => ref
          .watch(clientsGatewayProvider)
          .visits(wanted.clientId, historyLimit: wanted.historyLimit),
    );

/// Una cita de una ficha, mientras se ve su detalle.
final clientVisitProvider = FutureProvider.autoDispose
    .family<ClientVisit, ({String clientId, String appointmentId})>(
      (ref, wanted) => ref
          .watch(clientsGatewayProvider)
          .visit(wanted.clientId, wanted.appointmentId),
    );

/// Lo cobrado de una cita, mientras se ve su detalle.
final visitSalesProvider = FutureProvider.autoDispose
    .family<List<VisitSale>, String>(
      (ref, appointmentId) =>
          ref.watch(clientsGatewayProvider).visitSales(appointmentId),
    );

final clientAuthorizationsProvider = FutureProvider.autoDispose
    .family<List<ClientAuthorization>, String>(
      (ref, clientId) =>
          ref.watch(clientsGatewayProvider).authorizations(clientId),
    );

/// Los tipos de documento que se ofrecen al escribir los datos de una clienta.
final clientDocumentTypesProvider =
    FutureProvider.autoDispose<List<ClientDocumentType>>(
      (ref) => ref.watch(clientsGatewayProvider).documentTypes(),
    );

/// Las etiquetas del centro, las que ofrece y las que ya no, mientras se usan.
final clientTagsProvider = FutureProvider.autoDispose<List<ClientTag>>(
  (ref) => ref.watch(clientsGatewayProvider).tags(),
);

/// El saldo a favor de una clienta, mientras su ficha está abierta.
final clientCreditProvider = FutureProvider.autoDispose
    .family<ClientCredit, String>(
      (ref, clientId) => ref.watch(clientsGatewayProvider).credit(clientId),
    );

/// Las clientas que ya tienen un teléfono, mientras se da de alta a otra con él.
final clientDuplicatesProvider = FutureProvider.autoDispose
    .family<List<ClientListItem>, String>(
      (ref, phone) => ref.watch(clientsGatewayProvider).duplicates(phone),
    );

/// Si una clienta tiene alertas, para quien no puede leer lo que dicen.
final clientHasAlertsProvider = FutureProvider.autoDispose.family<bool, String>(
  (ref, clientId) => ref.watch(clientsGatewayProvider).hasAlerts(clientId),
);

/// La ficha clínica de una clienta, mientras su ficha está abierta. Se pide una sola vez
/// para todas sus pestañas: cada consulta queda en el registro de accesos.
final clinicalRecordProvider = FutureProvider.autoDispose
    .family<ClinicalRecord, String>(
      (ref, clientId) =>
          ref.watch(clientsGatewayProvider).clinicalRecord(clientId),
    );

/// Lo que ha firmado una clienta, mientras su ficha está abierta.
final signedDocumentsProvider = FutureProvider.autoDispose
    .family<List<SignedDocument>, String>(
      (ref, clientId) =>
          ref.watch(clientsGatewayProvider).signedDocuments(clientId),
    );

/// El archivo de un documento firmado, mientras se lee.
final signedDocumentProvider = FutureProvider.autoDispose
    .family<Uint8List, String>(
      (ref, documentId) =>
          ref.watch(clientsGatewayProvider).document(documentId),
    );

/// Una foto de una sesión, mientras se ve.
final sessionPhotoProvider = FutureProvider.autoDispose
    .family<Uint8List, String>(
      (ref, photoId) => ref.watch(clientsGatewayProvider).photo(photoId),
    );

/// Los métodos con los que se puede devolver saldo en dinero.
final creditRefundMethodsProvider =
    FutureProvider.autoDispose<List<RefundMethod>>(
      (ref) => ref.watch(clientsGatewayProvider).refundMethods(),
    );
