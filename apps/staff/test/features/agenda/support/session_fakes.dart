import 'dart:convert';
import 'dart:typed_data';

import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/photo_moment.dart';
import 'package:embed_staff/features/agenda/domain/model/session_note.dart';
import 'package:embed_staff/features/agenda/domain/model/session_note_field.dart';
import 'package:embed_staff/features/agenda/domain/port/session_gateway.dart';
import 'package:material_ui/material_ui.dart';

/// La plantilla de notas del láser: fototipo y zona obligatorios, potencia y lote.
const laserFields = [
  SessionNoteField(
    label: 'Fototipo',
    kind: NoteFieldKind.select,
    options: ['I', 'II', 'III', 'IV', 'V', 'VI'],
    mandatory: true,
  ),
  SessionNoteField(label: 'Zona', kind: NoteFieldKind.text, mandatory: true),
  SessionNoteField(
    label: 'Potencia',
    kind: NoteFieldKind.number,
    mandatory: false,
  ),
  SessionNoteField(
    label: 'Gel',
    kind: NoteFieldKind.productLot,
    mandatory: false,
  ),
];

/// Una imagen de verdad, la más pequeña posible: lo que devuelve la cámara de mentira.
final Uint8List tinyPhoto = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// Una cámara de mentira: en vez de lo que enfoca enseña dos botones, hacer la foto o salir.
Widget fakeCamera({
  required ValueChanged<Uint8List> onTaken,
  required VoidCallback onCancel,
}) => ColoredBox(
  color: const Color(0xFF222120),
  child: Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton(
          onPressed: () => onTaken(tinyPhoto),
          child: const Text('Disparar'),
        ),
        TextButton(
          onPressed: onCancel,
          child: const Text('Salir de la cámara'),
        ),
      ],
    ),
  ),
);

/// Un servidor de mentira para las notas y las fotos de sesión y el consentimiento en papel.
class FakeSessionGateway implements SessionGateway {
  /// Lo que hay del servicio: su plantilla y lo ya guardado.
  SessionNote stored = const SessionNote(
    fields: laserFields,
    values: {},
    complete: false,
  );

  /// Lo que falla la siguiente carga o el siguiente guardado, si se pone.
  AgendaFailure? failure;

  /// La clienta es menor de edad.
  bool minor = false;

  /// Las fotos de sesión guardadas, en orden.
  final photos = <({String lineId, PhotoMoment moment, Uint8List photo})>[];

  /// Los consentimientos en papel registrados.
  final papers =
      <
        ({
          String lineId,
          Uint8List photo,
          String? guardianName,
          String? guardianDocument,
        })
      >[];

  /// Lo que se ha guardado, en orden.
  final saved =
      <
        ({
          String lineId,
          Map<String, String> values,
          String observations,
          bool complete,
        })
      >[];

  @override
  Future<SessionNote> note(String appointmentId, String lineId) async {
    _failIfAsked();
    return stored;
  }

  @override
  Future<void> saveNote(
    String appointmentId,
    String lineId, {
    required Map<String, String> values,
    required String observations,
    required bool complete,
  }) async {
    _failIfAsked();
    saved.add((
      lineId: lineId,
      values: values,
      observations: observations,
      complete: complete,
    ));
  }

  @override
  Future<void> addPhoto(
    String appointmentId,
    String lineId, {
    required PhotoMoment moment,
    required Uint8List photo,
  }) async {
    _failIfAsked();
    photos.add((lineId: lineId, moment: moment, photo: photo));
  }

  @override
  Future<void> registerPaperConsent(
    String appointmentId,
    String lineId, {
    required Uint8List photo,
    String? guardianName,
    String? guardianDocument,
  }) async {
    _failIfAsked();
    // Como en el servidor: de una menor hay que decir quién firma con ella.
    if (minor && (guardianName == null || guardianDocument == null)) {
      throw const AgendaFailure(AgendaFailureReason.guardianRequired);
    }
    papers.add((
      lineId: lineId,
      photo: photo,
      guardianName: guardianName,
      guardianDocument: guardianDocument,
    ));
  }

  void _failIfAsked() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }
}
