import 'package:embed_shared/validation/email.dart';

import 'center_detail.dart';

/// Lo que el panel lleva de un centro y puede cambiar: cómo se llama, a quién se llama,
/// sus fechas y las notas. Se guarda entero: lo que no va, queda vacío.
class CenterData {
  const CenterData({
    required this.tradeName,
    required this.ownerName,
    required this.ownerEmail,
    this.ownerPhone = '',
    this.trialEndsOn,
    this.paidUntil,
    this.notes = '',
  });

  /// Lo que el centro tiene ahora.
  CenterData.of(CenterDetail center)
    : tradeName = center.tradeName,
      ownerName = center.ownerName ?? '',
      ownerEmail = center.ownerEmail,
      ownerPhone = center.ownerPhone ?? '',
      trialEndsOn = center.trialEndsOn,
      paidUntil = center.paidUntil,
      notes = center.notes ?? '';

  final String tradeName;
  final String ownerName;
  final String ownerEmail;
  final String ownerPhone;
  final DateTime? trialEndsOn;
  final DateTime? paidUntil;
  final String notes;

  /// Tiene lo que no puede faltar: nombre, y a quién se llama con un correo que vale.
  bool get valid =>
      tradeName.trim().isNotEmpty &&
      ownerName.trim().isNotEmpty &&
      looksLikeEmail(ownerEmail);

  /// Lo mismo, con la prueba acabando ese día.
  CenterData endingTrialOn(DateTime day) => _with(trialEndsOn: day);

  /// Lo mismo, pagado hasta ese día; `null` para quitarle la fecha.
  CenterData paidUntilDay(DateTime? day) => CenterData(
    tradeName: tradeName,
    ownerName: ownerName,
    ownerEmail: ownerEmail,
    ownerPhone: ownerPhone,
    trialEndsOn: trialEndsOn,
    paidUntil: day,
    notes: notes,
  );

  /// Lo mismo, con ese correo de contacto.
  CenterData contactingAt(String email) => _with(ownerEmail: email);

  CenterData _with({String? ownerEmail, DateTime? trialEndsOn}) => CenterData(
    tradeName: tradeName,
    ownerName: ownerName,
    ownerEmail: ownerEmail ?? this.ownerEmail,
    ownerPhone: ownerPhone,
    trialEndsOn: trialEndsOn ?? this.trialEndsOn,
    paidUntil: paidUntil,
    notes: notes,
  );
}
