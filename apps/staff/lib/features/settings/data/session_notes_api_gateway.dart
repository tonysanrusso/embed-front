import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/session_notes.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/session_notes_gateway.dart';
import 'settings_guard.dart';

/// Las plantillas de notas de sesión, contra la API de la app.
class SessionNotesApiGateway implements SessionNotesGateway {
  const SessionNotesApiGateway(this._client);

  final ApiClient _client;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-CAT-409': SettingsFailureReason.templateNameTaken,
    'ERR-CAT-4224': SettingsFailureReason.invalid,
    'ERR-CAT-4227': SettingsFailureReason.templateInUse,
  };

  static const _kinds = {
    dto.NoteFieldType.TEXT: NoteFieldKind.text,
    dto.NoteFieldType.NUMBER: NoteFieldKind.number,
    dto.NoteFieldType.SELECT: NoteFieldKind.select,
    dto.NoteFieldType.PRODUCT_LOT: NoteFieldKind.productLot,
  };

  static dto.SessionNoteTemplateRequest _request(
    NoteTemplateData data, {
    required bool active,
  }) {
    final clean = data.clean;
    return dto.SessionNoteTemplateRequest(
      name: clean.name,
      active: active,
      fields: [
        for (final field in clean.fields)
          dto.SessionNoteField(
            label: field.label,
            type: _kinds.entries
                .firstWhere((entry) => entry.value == field.kind)
                .key,
            options: field.options.isEmpty ? null : field.options,
            required_: field.required,
          ),
      ],
    );
  }

  @override
  Future<List<NoteTemplate>> templates() => guardSettings(() async {
    final found = await _client.send(
      (api) => api.getAppTemplatesApi().listSessionNoteTemplates(),
    );
    return [
      for (final template in found)
        NoteTemplate(
          id: template.id,
          active: template.active,
          data: NoteTemplateData(
            name: template.name,
            fields: [
              for (final field in template.fields)
                NoteField(
                  label: field.label,
                  kind: _kinds[field.type]!,
                  options: field.options ?? const [],
                  required: field.required_ ?? false,
                ),
            ],
          ),
        ),
    ];
  });

  @override
  Future<String> create(NoteTemplateData data) => guardSettings(() async {
    final created = await _client.send(
      (api) => api.getAppTemplatesApi().createSessionNoteTemplate(
        sessionNoteTemplateRequest: _request(data, active: true),
      ),
    );
    return created.id;
  }, reasons: _reasons);

  @override
  Future<void> update(
    String id,
    NoteTemplateData data, {
    required bool active,
  }) => guardSettings(
    () => _client.send(
      (api) => api.getAppTemplatesApi().updateSessionNoteTemplate(
        id: id,
        sessionNoteTemplateRequest: _request(data, active: active),
      ),
    ),
    reasons: _reasons,
  );
}
