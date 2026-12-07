import 'dart:convert';
import 'dart:typed_data';

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../domain/model/agenda_failure.dart';
import '../domain/model/photo_moment.dart';
import '../domain/model/session_note.dart';
import '../domain/model/session_note_field.dart';
import '../domain/port/session_gateway.dart';

/// Las notas y las fotos de la sesión contra la API de la app.
class SessionApiGateway implements SessionGateway {
  const SessionApiGateway(this._client);

  // Códigos de error del back (tabla de app-api.yaml) que aquí se distinguen: la cita ya
  // no existe o su servicio no admite eso como se veía; la clienta no autoriza fotos, y el
  // centro suspendido.
  static const _reasons = {
    'ERR-APT-404': AgendaFailureReason.outdated,
    'ERR-CLN-4221': AgendaFailureReason.outdated,
    'ERR-CLN-4228': AgendaFailureReason.photosNotAuthorized,
    'ERR-CTR-4031': AgendaFailureReason.centerSuspended,
  };

  final ApiClient _client;

  @override
  Future<SessionNote> note(String appointmentId, String lineId) =>
      _guarded(() async {
        final form = await _client.send(
          (api) => api.getAppClinicalApi().getSessionNote(
            id: appointmentId,
            lineId: lineId,
          ),
        );
        final saved = form.note;
        return SessionNote(
          fields: [
            for (final field in form.fields)
              SessionNoteField(
                label: field.label,
                kind: switch (field.type) {
                  dto.NoteFieldType.TEXT => NoteFieldKind.text,
                  dto.NoteFieldType.NUMBER => NoteFieldKind.number,
                  dto.NoteFieldType.SELECT => NoteFieldKind.select,
                  dto.NoteFieldType.PRODUCT_LOT => NoteFieldKind.productLot,
                },
                options: field.options ?? const [],
                mandatory: field.required_ ?? false,
              ),
          ],
          values: {
            for (final value in saved?.values ?? const <dto.SessionNoteValue>[])
              value.label: ?value.value,
          },
          observations: saved?.freeText,
          complete: saved?.complete ?? false,
        );
      });

  @override
  Future<void> saveNote(
    String appointmentId,
    String lineId, {
    required Map<String, String> values,
    required String observations,
    required bool complete,
  }) => _guarded(() async {
    final text = observations.trim();
    await _client.send(
      (api) => api.getAppClinicalApi().saveSessionNote(
        id: appointmentId,
        lineId: lineId,
        sessionNoteRequest: dto.SessionNoteRequest(
          values: [
            for (final MapEntry(key: label, :value) in values.entries)
              if (value.trim().isNotEmpty)
                dto.SessionNoteValue(label: label, value: value.trim()),
          ],
          freeText: text.isEmpty ? null : text,
          complete: complete,
        ),
      ),
    );
  });

  @override
  Future<void> addPhoto(
    String appointmentId,
    String lineId, {
    required PhotoMoment moment,
    required Uint8List photo,
  }) => _guarded(() async {
    await _client.send(
      (api) => api.getAppClinicalApi().addSessionPhoto(
        id: appointmentId,
        lineId: lineId,
        sessionPhotoRequest: dto.SessionPhotoRequest(
          moment: switch (moment) {
            PhotoMoment.before => dto.PhotoMoment.BEFORE,
            PhotoMoment.after => dto.PhotoMoment.AFTER,
          },
          content: base64Encode(photo),
        ),
      ),
    );
  });

  @override
  Future<List<Uint8List>> savedPhotos(
    String appointmentId,
    String lineId, {
    required PhotoMoment moment,
  }) => _guarded(() async {
    final wanted = switch (moment) {
      PhotoMoment.before => dto.PhotoMoment.BEFORE,
      PhotoMoment.after => dto.PhotoMoment.AFTER,
    };
    final saved = await _client.send(
      (api) => api.getAppClinicalApi().listSessionPhotos(
        id: appointmentId,
        lineId: lineId,
      ),
    );
    // Una detrás de otra: son pocas, y así un fallo se traduce como los demás.
    final files = <Uint8List>[];
    for (final photo in saved) {
      if (photo.moment == wanted) {
        files.add(
          await _client.send(
            (api) => api.getAppClinicalApi().getPhotoFile(id: photo.id),
          ),
        );
      }
    }
    return files;
  });

  Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const AgendaFailure(AgendaFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw AgendaFailure(
        _reasons[rejection.code] ?? AgendaFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const AgendaFailure(AgendaFailureReason.unexpected);
    }
  }
}
