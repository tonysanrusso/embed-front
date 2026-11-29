import 'center_status.dart';

/// Lo que la plataforma enciende o apaga a un centro.
enum CenterModule { clinicalRecord, clinicalPhotos }

/// Quién emite los comprobantes del centro: él por su cuenta, la plataforma, o su proveedor.
enum BillingMode { external, managed, ownProvider }

/// Un centro, por dentro: lo que la plataforma lleva de él y lo que él ha puesto de sí.
class CenterDetail with CenterDeadline {
  const CenterDetail({
    required this.id,
    required this.tradeName,
    required this.status,
    required this.countryCode,
    required this.currency,
    required this.locale,
    required this.createdOn,
    required this.ownerEmail,
    required this.billingMode,
    required this.modules,
    this.trialEndsOn,
    this.paidUntil,
    this.ownerName,
    this.ownerPhone,
    this.notes,
    this.legalName,
    this.taxId,
    this.centerTypes = const [],
  });

  final String id;
  final String tradeName;
  @override
  final CenterStatus status;
  final String countryCode;

  /// Su moneda y su idioma, por sus códigos (`PEN`, `es-PE`).
  final String currency;
  final String locale;

  /// Cuándo se dio de alta, en la hora de quien mira el panel.
  final DateTime createdOn;

  @override
  final DateTime? trialEndsOn;
  @override
  final DateTime? paidUntil;

  /// El contacto del centro. Con qué correo entra cada quien es otra cosa: lo dicen sus
  /// administradores.
  final String? ownerName;
  final String ownerEmail;
  final String? ownerPhone;

  /// Notas del panel: el centro no las ve.
  final String? notes;

  /// Lo que el centro ha puesto en sus ajustes; `null` o vacío mientras no lo ha hecho.
  final String? legalName;
  final String? taxId;

  /// A qué se dedica, por los códigos de sus tipos de centro.
  final List<String> centerTypes;
  final BillingMode billingMode;

  /// Los módulos que tiene encendidos.
  final Set<CenterModule> modules;
}
