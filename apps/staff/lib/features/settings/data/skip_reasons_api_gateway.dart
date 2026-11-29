import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/settings_failure.dart';
import '../domain/model/skip_reasons.dart';
import '../domain/port/skip_reasons_gateway.dart';
import 'settings_guard.dart';

/// Los motivos para saltarse un paso, contra la API de la app.
class SkipReasonsApiGateway implements SkipReasonsGateway {
  const SkipReasonsApiGateway(this._client);

  final ApiClient _client;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-APT-4091': SettingsFailureReason.skipReasonTaken,
    'ERR-APT-4231': SettingsFailureReason.invalid,
  };

  // El consentimiento no se puede saltar: un motivo suyo no se ofrecería nunca.
  static const _steps = {
    dto.FlowStepType.REGISTRATION_DATA: SkipStep.registration,
    dto.FlowStepType.PRIVACY_POLICY: SkipStep.privacyPolicy,
    dto.FlowStepType.PHOTO_AUTHORIZATION: SkipStep.photoAuthorization,
    dto.FlowStepType.HEALTH_QUESTIONNAIRE: SkipStep.healthQuestionnaire,
    dto.FlowStepType.PHOTOS_BEFORE: SkipStep.photosBefore,
    dto.FlowStepType.SESSION_NOTES: SkipStep.sessionNotes,
    dto.FlowStepType.PHOTOS_AFTER: SkipStep.photosAfter,
  };

  /// Todos, los que se ofrecen y los que se quitaron.
  Future<List<dto.SkipReasonResponse>> _all() =>
      _client.send((api) => api.getAppFlowApi().listSkipReasons());

  static SkipStep? _step(dto.SkipReasonResponse reason) {
    final type = reason.stepType;
    return type == null ? SkipStep.any : _steps[type];
  }

  Future<void> _save(String id, String description, {required bool active}) =>
      _client.send(
        (api) => api.getAppFlowApi().updateSkipReason(
          id: id,
          skipReasonUpdateRequest: dto.SkipReasonUpdateRequest(
            description: description,
            active: active,
          ),
        ),
      );

  @override
  Future<List<SkipReasonEntry>> reasons() => guardSettings(() async {
    return [
      for (final reason in await _all())
        if (reason.active)
          if (_step(reason) case final step?)
            SkipReasonEntry(
              id: reason.id,
              step: step,
              description: reason.description,
            ),
    ];
  });

  @override
  Future<void> add(SkipStep step, String description) => guardSettings(
    () async {
      // Uno que se quitó sigue existiendo con ese nombre: se recupera.
      final removed = (await _all())
          .where(
            (reason) =>
                !reason.active &&
                _step(reason) == step &&
                reason.description.toLowerCase() == description.toLowerCase(),
          )
          .firstOrNull;
      if (removed != null) {
        await _save(removed.id, description, active: true);
        return;
      }
      await _client.send(
        (api) => api.getAppFlowApi().createSkipReason(
          skipReasonRequest: dto.SkipReasonRequest(
            stepType: step == SkipStep.any
                ? null
                : _steps.entries.firstWhere((entry) => entry.value == step).key,
            description: description,
          ),
        ),
      );
    },
    reasons: _reasons,
  );

  @override
  Future<void> rename(String id, String description) => guardSettings(
    () => _save(id, description, active: true),
    reasons: _reasons,
  );

  @override
  Future<void> remove(String id) => guardSettings(() async {
    final reason = (await _all()).firstWhere((reason) => reason.id == id);
    await _save(id, reason.description, active: false);
  }, reasons: _reasons);
}
