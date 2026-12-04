import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../l10n/app_localizations.dart';
import '../application/client_mode_controller.dart';
import '../application/client_mode_state.dart';
import '../domain/model/client_mode_failure.dart';
import '../domain/model/client_step.dart';
import '../domain/model/client_visit.dart';
import 'widgets/client_done_view.dart';
import 'widgets/client_frame.dart';
import 'widgets/guardian_step_view.dart';
import 'widgets/permissions_step_view.dart';
import 'widgets/questionnaire_step_view.dart';
import 'widgets/sign_step_view.dart';

/// El modo clienta: la tablet en manos de la clienta, que hace solo lo que le falta antes
/// de pasar a cabina: sus datos, el cuestionario y una sola firma al final. Tapa toda la app y no deja llegar a nada más; al acabar, o si la
/// devuelve antes, la tablet queda bloqueada hasta que alguien del personal ponga su PIN.
class ClientModeFlow extends ConsumerWidget {
  const ClientModeFlow({
    required this.appointmentId,
    required this.clientId,
    required this.centerName,
    required this.onReturn,
    required this.onAbort,
    super.key,
  });

  final String appointmentId;
  final String clientId;
  final String centerName;

  /// La tablet vuelve al personal después de haber estado en manos de la clienta: hay que
  /// bloquearla.
  final VoidCallback onReturn;

  /// No se ha llegado a entregar la tablet: se vuelve a la agenda sin más.
  final VoidCallback onAbort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final key = (appointmentId: appointmentId, clientId: clientId);
    final state = ref.watch(clientModeControllerProvider(key));
    final controller = ref.read(clientModeControllerProvider(key).notifier);
    final visit = state.visit;
    final failure = state.failure;

    if (visit == null) {
      return failure == null
          ? const Material(
              color: AppColors.stone,
              child: Center(child: CircularProgressIndicator()),
            )
          : _LoadFailure(
              message: failure.reason == ClientModeFailureReason.unreachable
                  ? l10n.errorUnreachable
                  : l10n.clientLoadError,
              onRetry: controller.retry,
              onAbort: onAbort,
            );
    }
    final step = state.step;
    if (step == null) {
      return ClientDoneView(
        centerName: centerName,
        firstName: visit.firstName,
        declined: state.ended,
        onStaff: onReturn,
      );
    }
    return ClientFrame(
      centerName: centerName,
      step: state.index + 1,
      total: state.steps.length,
      notice: failure == null ? null : _failureText(l10n, failure),
      onReturn: onReturn,
      child: _step(l10n, state, visit, step, controller),
    );
  }

  Widget _step(
    AppLocalizations l10n,
    ClientModeState state,
    ClientVisit visit,
    ClientStep step,
    ClientModeController controller,
  ) {
    // Solo se la saluda en lo primero que ve.
    final greeting = state.index == 0
        ? l10n.clientHello(visit.firstName)
        : null;
    // Cada pantalla con su propio estado: al volver a una, empieza de lo guardado.
    final key = ValueKey(state.index);
    return switch (step) {
      GuardianStep() => GuardianStepView(
        key: key,
        clientName: visit.firstName,
        onContinue: controller.identifyGuardian,
      ),
      PermissionsStep() => PermissionsStepView(
        key: key,
        step: step,
        greeting: greeting,
        privacySaved: state.saved.contains(SavedPart.privacy),
        photosSaved: state.saved.contains(SavedPart.photos),
        optionalSaved: {
          for (final permission in OptionalPermission.values)
            if (state.saved.contains(SavedPart.ofOptional(permission)))
              permission,
        },
        busy: state.busy,
        onAnswer: controller.answerPermissions,
      ),
      QuestionnaireStep() => QuestionnaireStepView(
        key: key,
        step: step,
        greeting: greeting,
        filling: !step.confirmable || state.refilling,
        initial: state.answers,
        busy: state.busy,
        onConfirm: controller.confirmQuestionnaire,
        onRefill: controller.refillQuestionnaire,
        onKeep: controller.keepAnswers,
      ),
      SignStep() => SignStepView(
        key: key,
        step: step,
        questionnaire: visit.questionnaire,
        answers: state.answers,
        greeting: greeting,
        signerName: visit.clientName,
        // Si es menor de edad, quien la acompaña firma con ella.
        guardianName: state.guardian?.name,
        revisable: !state.saved.contains(SavedPart.questionnaire),
        busy: state.busy,
        onSign: (signature, guardianSignature) =>
            controller.sign(signature, guardianSignature: guardianSignature),
        onRevise: controller.reviseAnswers,
      ),
    };
  }

  static String _failureText(
    AppLocalizations l10n,
    ClientModeFailure failure,
  ) => switch (failure.reason) {
    ClientModeFailureReason.unreachable => l10n.errorUnreachable,
    ClientModeFailureReason.centerSuspended => l10n.errorCenterSuspended,
    ClientModeFailureReason.recordIncomplete => l10n.clientRecordIncomplete,
    ClientModeFailureReason.alreadyResolved ||
    ClientModeFailureReason.unexpected => l10n.clientSaveError,
  };
}

/// No se ha podido preparar la tablet para la clienta. Lo ve el personal, que aún la tiene
/// en la mano: puede reintentar o volver a la agenda sin más.
class _LoadFailure extends StatelessWidget {
  const _LoadFailure({
    required this.message,
    required this.onRetry,
    required this.onAbort,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onAbort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.stone,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 28),
              FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onAbort,
                child: Text(l10n.clientBackToAgenda),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
