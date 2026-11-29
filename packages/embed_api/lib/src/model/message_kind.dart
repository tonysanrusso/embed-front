//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// APPOINTMENT_REMINDER: recordatorio de la cita, la vispera; por email y por WhatsApp. Los demas, solo por email. RESCHEDULE_NOTICE: aviso de que la cita se ha llevado a otro dia. RECEIPT_DELIVERY: envio del comprobante de una compra. SIGNED_DOCUMENT: copia de un documento que la clienta ha firmado. 
enum MessageKind {
  @JsonValue(r'APPOINTMENT_REMINDER')
  APPOINTMENT_REMINDER(r'APPOINTMENT_REMINDER'),
  @JsonValue(r'RESCHEDULE_NOTICE')
  RESCHEDULE_NOTICE(r'RESCHEDULE_NOTICE'),
  @JsonValue(r'RECEIPT_DELIVERY')
  RECEIPT_DELIVERY(r'RECEIPT_DELIVERY'),
  @JsonValue(r'SIGNED_DOCUMENT')
  SIGNED_DOCUMENT(r'SIGNED_DOCUMENT');

  const MessageKind(this.value);

  final String value;

  @override
  String toString() => value;
}
