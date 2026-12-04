import 'dart:typed_data';

import '../model/client_attendance.dart';
import '../model/client_visits.dart';
import '../model/client_authorization.dart';
import '../model/client_credit.dart';
import '../model/client_document_type.dart';
import '../model/client_draft.dart';
import '../model/client_list_item.dart';
import '../model/client_page.dart';
import '../model/client_profile.dart';
import '../model/client_tag.dart';
import '../model/clinical_record.dart';

/// Lo que las clientas necesitan del servidor. Las operaciones lanzan `ClientsFailure`.
abstract interface class ClientsGateway {
  /// Las clientas en uso cuyo nombre, teléfono o documento contiene [text], por nombre;
  /// con [text] vacío, todas. [page] empieza en cero.
  Future<ClientPage> search(String text, {required int page});

  /// Los datos de la ficha de una clienta.
  Future<ClientProfile> profile(String clientId);

  /// Sus faltas.
  Future<ClientAttendance> attendance(String clientId);

  /// Sus citas: lo que tiene por delante, las veces que ha venido, y de su historial las
  /// [historyLimit] más recientes.
  Future<ClientVisits> visits(String clientId, {required int historyLimit});

  /// Una cita suya, con sus servicios, para abrir su detalle.
  Future<ClientVisit> visit(String clientId, String appointmentId);

  /// Lo cobrado de una cita, su adelanto incluido, de lo más reciente a lo más antiguo.
  /// Solo lo puede pedir quien lleva la caja.
  Future<List<VisitSale>> visitSales(String appointmentId);

  /// Lo que ha respondido a cada autorización que el centro le pide.
  Future<List<ClientAuthorization>> authorizations(String clientId);

  /// Los tipos de documento de identidad que se ofrecen en el país del centro, en su orden.
  Future<List<ClientDocumentType>> documentTypes();

  /// Las etiquetas del centro, por nombre: las que ofrece y las que ya no.
  Future<List<ClientTag>> tags();

  /// Crea una etiqueta, que queda ofrecida desde ya.
  Future<ClientTag> createTag({required String name, int? color});

  /// Cambia el nombre o el color de una etiqueta, o si el centro la sigue ofreciendo.
  Future<void> updateTag(ClientTag tag);

  /// Su saldo a favor, en la moneda del centro. Lo consulta quien lleva la caja:
  /// recepción y las administradoras.
  Future<ClientCredit> credit(String clientId);

  /// Los métodos con los que se puede devolver saldo en dinero.
  Future<List<RefundMethod>> refundMethods();

  /// Devuelve en dinero parte del saldo a favor de una clienta, o todo, y dice cómo
  /// queda. Solo una administradora.
  Future<ClientCredit> refundCredit(
    String clientId, {
    required double amount,
    required String methodId,
  });

  /// Justifica una falta, con su motivo: sigue en el historial, pero deja de contar para
  /// pedirle adelanto.
  Future<void> justifyIncident(String incidentId, String reason);

  /// Apunta lo que la clienta dice ahora de una autorización, fuera de una cita. Si es
  /// menor de edad, con [guardian]: quien responde con ella.
  Future<void> answerAuthorization(
    String clientId,
    AuthorizationKind kind, {
    required bool accepted,
    AuthorizationGuardian? guardian,
  });

  /// Las clientas en uso que ya tienen ese teléfono: un aviso antes de dar de alta otra.
  Future<List<ClientListItem>> duplicates(String phone);

  /// Da de alta una clienta y devuelve su identificador. No rechaza duplicados.
  Future<String> register(ClientDraft draft);

  /// Rectifica los datos de una clienta. Sus datos fiscales no cambian.
  Future<void> update(String clientId, ClientDraft draft);

  /// Pide el archivo con todo lo de una clienta. Se prepara aparte y, cuando está listo,
  /// se guarda desde la lista de copias del centro.
  Future<void> requestExport(String clientId);

  /// Fusiona dos fichas de la misma clienta: [keepId] se conserva y recibe el historial de
  /// [duplicateId], que deja de usarse. No se deshace.
  Future<void> merge({required String keepId, required String duplicateId});

  /// Suprime los datos personales de una clienta. No se deshace.
  Future<void> suppress(String clientId);

  /// Si tiene alertas activas en su ficha clínica. Es lo único que sabe de ella quien no
  /// tiene permiso clínico.
  Future<bool> hasAlerts(String clientId);

  /// Su ficha clínica. Solo la puede pedir quien tiene permiso clínico, y queda
  /// registrado como acceso a su ficha.
  Future<ClinicalRecord> clinicalRecord(String clientId);

  /// Lo que ha firmado, de lo más reciente a lo más antiguo. Pide permiso clínico, pero no
  /// que el centro lleve ficha clínica. Queda registrado como acceso.
  Future<List<SignedDocument>> signedDocuments(String clientId);

  /// Anota en su ficha una alergia o una contraindicación. Pide permiso clínico.
  Future<void> addAlert(
    String clientId, {
    required AlertKind kind,
    required String description,
  });

  /// Retira una alerta: deja de avisar, pero se conserva. Pide permiso clínico.
  Future<void> removeAlert(String alertId);

  /// Anota una prueba de alergia que se le ha hecho. Pide permiso clínico.
  Future<void> addAllergyTest(String clientId, AllergyTest test);

  /// El archivo de un documento firmado: su PDF. Pide permiso clínico y cada descarga
  /// queda registrada.
  Future<Uint8List> document(String documentId);

  /// Una foto de una sesión, tal como se guardó. Pide permiso clínico y queda registrado.
  Future<Uint8List> photo(String photoId);
}
