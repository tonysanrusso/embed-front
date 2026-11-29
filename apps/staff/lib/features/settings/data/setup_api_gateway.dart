import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/center_setup.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/setup_gateway.dart';
import 'settings_guard.dart';

/// La puesta en marcha del centro, contra la API de la app.
class SetupApiGateway implements SetupGateway {
  const SetupApiGateway(this._client);

  final ApiClient _client;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-CTR-4224': SettingsFailureReason.invalid,
    'ERR-CTR-4226': SettingsFailureReason.invalid,
  };

  static const _steps = {
    dto.OnboardingStep.BUSINESS_DATA: SetupStep.businessData,
    dto.OnboardingStep.CENTER_TYPE: SetupStep.centerType,
    dto.OnboardingStep.OPENING_HOURS: SetupStep.openingHours,
    dto.OnboardingStep.RESOURCES: SetupStep.resources,
    dto.OnboardingStep.CATALOG: SetupStep.catalog,
    dto.OnboardingStep.TEAM: SetupStep.team,
    dto.OnboardingStep.DOCUMENTS: SetupStep.documents,
    dto.OnboardingStep.CASH: SetupStep.cash,
    dto.OnboardingStep.PRIVACY_POLICY: SetupStep.privacyPolicy,
  };

  @override
  Future<SetupProgress> progress() => guardSettings(() async {
    final progress = await _client.send(
      (api) => api.getAppOnboardingApi().getOnboarding(),
    );
    return SetupProgress(
      steps: [
        for (final state in progress.steps)
          SetupStepState(
            step: _steps[state.step]!,
            status: switch (state.status) {
              dto.OnboardingStepStatus.PENDING => SetupStatus.pending,
              dto.OnboardingStepStatus.DONE => SetupStatus.done,
              dto.OnboardingStepStatus.SKIPPED => SetupStatus.skipped,
            },
            minimum: state.minimum,
            manual: !state.derived,
            skippable: state.skippable,
          ),
      ],
      percent: progress.completedPercent,
      readyToBook: progress.readyToBook,
    );
  });

  @override
  Future<void> mark(SetupStep step, SetupStatus status) => guardSettings(
    () => _client.send(
      (api) => api.getAppOnboardingApi().markOnboardingStep(
        step: _steps.entries.firstWhere((entry) => entry.value == step).key,
        onboardingStepMarkRequest: dto.OnboardingStepMarkRequest(
          status: switch (status) {
            SetupStatus.pending => dto.OnboardingStepStatus.PENDING,
            SetupStatus.done => dto.OnboardingStepStatus.DONE,
            SetupStatus.skipped => dto.OnboardingStepStatus.SKIPPED,
          },
        ),
      ),
    ),
    reasons: _reasons,
  );

  @override
  Future<List<BaseService>> baseCatalog() => guardSettings(() async {
    final services = await _client.send(
      (api) => api.getAppOnboardingApi().listBaseCatalog(),
    );
    return [
      for (final service in services)
        BaseService(
          id: service.id,
          category: service.categoryName,
          name: service.name,
          durationMinutes: service.durationMinutes,
        ),
    ];
  });

  @override
  Future<int> adopt(BaseCatalogChoice choice) => guardSettings(() async {
    final adopted = await _client.send(
      (api) => api.getAppOnboardingApi().adoptBaseCatalog(
        baseCatalogAdoptionRequest: dto.BaseCatalogAdoptionRequest(
          professionalIds: choice.professionalIds,
          services: [
            for (final MapEntry(key: id, value: price) in choice.prices.entries)
              dto.BaseCatalogAdoptionRequestServicesInner(
                baseServiceId: id,
                price: price!,
              ),
          ],
        ),
      ),
    );
    return adopted.created;
  }, reasons: _reasons);
}
